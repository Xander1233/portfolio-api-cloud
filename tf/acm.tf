# CloudFront requires its ACM certificate to live in us-east-1.
# Covers the zone apex plus any subdomain (api., www., ...), validated through Cloudflare DNS.
resource "aws_acm_certificate" "this" {
  provider = aws.us

  domain_name               = var.cf_dns_zone
  subject_alternative_names = ["*.${var.cf_dns_zone}"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-cert"
  })
}

# The apex and the wildcard share one validation CNAME, so group by record name.
resource "cloudflare_dns_record" "acm_validation" {
  # Keyed by the (statically known) domain name; only the apex entry is needed.
  for_each = {
    for dvo in aws_acm_certificate.this.domain_validation_options :
    dvo.domain_name => dvo if dvo.domain_name == var.cf_dns_zone
  }

  zone_id = data.cloudflare_zone.this.id
  name    = trimsuffix(each.value.resource_record_name, ".")
  content = trimsuffix(each.value.resource_record_value, ".")
  type    = each.value.resource_record_type
  ttl     = 60
  proxied = false
  comment = "ACM DNS validation"
}

resource "aws_acm_certificate_validation" "this" {
  provider = aws.us

  certificate_arn         = aws_acm_certificate.this.arn
  validation_record_fqdns = [for dvo in aws_acm_certificate.this.domain_validation_options : dvo.resource_record_name]

  depends_on = [cloudflare_dns_record.acm_validation]
}

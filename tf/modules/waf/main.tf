locals {
  managed_rule_groups = [
    "AWSManagedRulesAmazonIpReputationList",
    "AWSManagedRulesCommonRuleSet",
    "AWSManagedRulesKnownBadInputsRuleSet",
  ]
}

# CloudFront-scope WAF ACL. Must be created with a provider for us-east-1.
# Mirrors the "CreatedByCloudFront" ACL: every rule is in Count mode (monitor only).
# Switch rule_action_mode to "block" to enforce.
resource "aws_wafv2_web_acl" "this" {
  name        = var.name
  description = var.description
  scope       = "CLOUDFRONT"

  default_action {
    allow {}
  }

  dynamic "rule" {
    for_each = var.enable_rules ? [1] : []

    content {
      name     = "AWS-RateBasedRule-IP-${var.rate_limit}-CreatedByCloudFront"
      priority = 0

      action {
        dynamic "count" {
          for_each = var.rule_action_mode == "count" ? [1] : []
          content {}
        }
        dynamic "block" {
          for_each = var.rule_action_mode == "block" ? [1] : []
          content {}
        }
      }

      statement {
        rate_based_statement {
          limit                 = var.rate_limit
          evaluation_window_sec = 300
          aggregate_key_type    = "IP"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        sampled_requests_enabled   = true
        metric_name                = "AWS-RateBasedRule-IP-${var.rate_limit}-CreatedByCloudFront"
      }
    }
  }

  dynamic "rule" {
    for_each = var.enable_rules ? { for idx, name in local.managed_rule_groups : name => idx + 1 } : {}

    content {
      name     = "AWS-${rule.key}"
      priority = rule.value

      override_action {
        dynamic "count" {
          for_each = var.rule_action_mode == "count" ? [1] : []
          content {}
        }
        dynamic "none" {
          for_each = var.rule_action_mode == "block" ? [1] : []
          content {}
        }
      }

      statement {
        managed_rule_group_statement {
          vendor_name = "AWS"
          name        = rule.key
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        sampled_requests_enabled   = true
        metric_name                = "AWS-${rule.key}"
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    sampled_requests_enabled   = true
    metric_name                = var.name
  }

  tags = var.tags
}

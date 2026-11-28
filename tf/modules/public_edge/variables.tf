variable "name_prefix" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "cloudflare_zone_id" {
  type = string
}

variable "public_domain_name" {
  type = string
}

variable "certificate_arn" {
  type = string
}

variable "web_acl_arn" {
  type = string
}

variable "public_bucket_name" {
  type = string
}

variable "name" {
  description = "Web ACL name."
  type        = string
}

variable "description" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "enable_rules" {
  description = "Attach the rate-limit rule and AWS managed rule groups. False creates an empty ACL."
  type        = bool
  default     = true
}

variable "rate_limit" {
  description = "Requests per 5 minutes per IP before the rate rule triggers."
  type        = number
  default     = 100
}

variable "rule_action_mode" {
  description = "\"count\" (monitor only, matches the old ACL) or \"block\" (enforce)."
  type        = string
  default     = "count"

  validation {
    condition     = contains(["count", "block"], var.rule_action_mode)
    error_message = "rule_action_mode must be \"count\" or \"block\"."
  }
}

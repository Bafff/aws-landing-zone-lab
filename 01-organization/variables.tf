variable "sso_user_name" {
  description = "Identity Store username of the human operator. Personal data, supplied via gitignored terraform.tfvars (see ADR-0003)."
  type        = string

  validation {
    condition     = length(var.sso_user_name) > 0
    error_message = "sso_user_name must not be empty."
  }
}

variable "account_emails" {
  description = "Root email address for each member account, keyed by account short name. Immutable after account creation."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["security", "shared", "dev", "prod"] : contains(keys(var.account_emails), k)])
    error_message = "account_emails must contain keys: security, shared, dev, prod."
  }
}

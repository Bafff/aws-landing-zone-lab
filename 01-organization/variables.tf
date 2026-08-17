variable "account_emails" {
  description = "Root email address for each member account, keyed by account short name. Immutable after account creation."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["security", "shared", "dev", "prod"] : contains(keys(var.account_emails), k)])
    error_message = "account_emails must contain keys: security, shared, dev, prod."
  }
}

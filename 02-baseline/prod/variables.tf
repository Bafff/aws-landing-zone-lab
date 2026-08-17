variable "guardduty_member_email" {
  description = "Root email of this account, needed for GuardDuty member association. Instance configuration — never committed (ADR-0003)."
  type        = string
}

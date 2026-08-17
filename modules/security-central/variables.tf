variable "organization_id" {
  description = "AWS Organization ID (o-...); used in the CloudTrail bucket policy organization write path"
  type        = string
}

variable "management_account_id" {
  description = "Management account ID that owns the organization trail"
  type        = string
}

variable "member_account_ids" {
  description = "Account IDs allowed to deliver AWS Config history and snapshots to the central bucket"
  type        = list(string)
}

variable "trail_name" {
  description = "Name of the organization CloudTrail trail"
  type        = string
  default     = "org-trail"
}

variable "log_retention_days" {
  description = "Days to keep CloudTrail and Config objects before expiration"
  type        = number
  default     = 180
}

variable "guardduty_disabled_features" {
  description = "Optional GuardDuty protection plans kept explicitly disabled (some bill per vCPU-hour or per data volume; AWS may enable some by default otherwise)"
  type        = list(string)
  default = [
    "S3_DATA_EVENTS",
    "EKS_AUDIT_LOGS",
    "EBS_MALWARE_PROTECTION",
    "RDS_LOGIN_EVENTS",
    "LAMBDA_NETWORK_LOGS",
    "RUNTIME_MONITORING",
  ]
}

variable "config_bucket" {
  description = "Name of the central AWS Config delivery bucket (in the security account)"
  type        = string
}

variable "config_resource_types" {
  description = "Resource types the Config recorder tracks. Kept narrow on purpose: Config bills per configuration item recorded."
  type        = list(string)
  default = [
    "AWS::EC2::SecurityGroup",
    "AWS::EC2::VPC",
    "AWS::IAM::Policy",
    "AWS::IAM::Role",
    "AWS::IAM::User",
    "AWS::S3::Bucket",
  ]
}

variable "security_detector_id" {
  description = "GuardDuty detector ID of the delegated admin (security) account, used for member association"
  type        = string
}

variable "create_guardduty_detector" {
  description = "Create a GuardDuty detector in this account. False for the security account, whose detector was auto-created on delegated-admin designation."
  type        = bool
  default     = true
}

variable "enable_guardduty_membership" {
  description = "Associate this account as a GuardDuty member of the security admin. False for the security account itself."
  type        = bool
  default     = true
}

variable "guardduty_member_email" {
  description = "Root email of this account, required by the GuardDuty member association API. Instance configuration — never committed (ADR-0003)."
  type        = string
  default     = null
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

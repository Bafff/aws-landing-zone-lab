output "cloudtrail_bucket" {
  description = "Name of the central CloudTrail archive bucket"
  value       = module.security_central.cloudtrail_bucket
}

output "config_bucket" {
  description = "Name of the central AWS Config delivery bucket"
  value       = module.security_central.config_bucket
}

output "security_detector_id" {
  description = "GuardDuty detector ID of the delegated admin (security) account"
  value       = module.security_central.security_detector_id
}

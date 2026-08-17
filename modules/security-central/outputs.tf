output "cloudtrail_bucket" {
  description = "Name of the central CloudTrail archive bucket"
  value       = aws_s3_bucket.cloudtrail.id
}

output "config_bucket" {
  description = "Name of the central AWS Config delivery bucket"
  value       = aws_s3_bucket.config.id
}

output "security_detector_id" {
  description = "GuardDuty detector ID of the delegated admin (security) account"
  value       = data.aws_guardduty_detector.security.id
}

output "trail_arn" {
  description = "ARN of the organization CloudTrail trail"
  value       = aws_cloudtrail.org.arn
}

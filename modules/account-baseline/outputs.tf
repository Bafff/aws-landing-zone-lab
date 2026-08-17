output "guardduty_detector_id" {
  description = "GuardDuty detector ID in this account. Null for the security account: its detector was auto-created by the delegated-admin designation (01-organization) and is managed in modules/security-central."
  value       = var.create_guardduty_detector ? aws_guardduty_detector.this[0].id : null
}

output "config_recorder_name" {
  description = "Name of the Config recorder in this account"
  value       = aws_config_configuration_recorder.this.name
}

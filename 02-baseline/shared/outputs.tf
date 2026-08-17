output "guardduty_detector_id" {
  description = "GuardDuty detector ID in this account"
  value       = module.account_baseline.guardduty_detector_id
}

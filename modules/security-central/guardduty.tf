# Organization-level GuardDuty settings, applied in the delegated admin
# account. The admin detector itself was auto-created when the delegated
# admin was designated (01-organization), so it is read via a data source
# rather than managed here.
#
# Member detectors are explicit resources in each account's baseline
# (modules/account-baseline), so auto-enable stays off: an account joins
# GuardDuty when its baseline layer is applied, not implicitly.

data "aws_guardduty_detector" "security" {}

resource "aws_guardduty_organization_configuration" "this" {
  detector_id                      = data.aws_guardduty_detector.security.id
  auto_enable_organization_members = "NONE"
}

# Optional protection plans bill separately (some per vCPU-hour of running
# workloads) and AWS enables some of them by default; keep every plan
# explicitly disabled on the admin detector and for the organization.
#
# RUNTIME_MONITORING carries agent-management sub-features that the API
# always reports back; they must be declared (disabled) too, or every plan
# would try to strip them — a perpetual diff. The provider compares these
# blocks as an ordered list, so the order below must match what the API
# returns.
locals {
  runtime_monitoring_agents = [
    "ECS_FARGATE_AGENT_MANAGEMENT",
    "EC2_AGENT_MANAGEMENT",
    "EKS_ADDON_MANAGEMENT",
  ]
}

resource "aws_guardduty_detector_feature" "security" {
  for_each = toset(var.guardduty_disabled_features)

  detector_id = data.aws_guardduty_detector.security.id
  name        = each.value
  status      = "DISABLED"

  dynamic "additional_configuration" {
    for_each = each.value == "RUNTIME_MONITORING" ? local.runtime_monitoring_agents : []

    content {
      name   = additional_configuration.value
      status = "DISABLED"
    }
  }
}

resource "aws_guardduty_organization_configuration_feature" "this" {
  for_each = toset(var.guardduty_disabled_features)

  detector_id = data.aws_guardduty_detector.security.id
  name        = each.value
  auto_enable = "NONE"

  dynamic "additional_configuration" {
    for_each = each.value == "RUNTIME_MONITORING" ? local.runtime_monitoring_agents : []

    content {
      name        = additional_configuration.value
      auto_enable = "NONE"
    }
  }

  depends_on = [aws_guardduty_organization_configuration.this]
}

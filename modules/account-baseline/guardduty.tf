# Explicit member detector plus association with the delegated admin. The
# detector must exist before CreateMembers runs, otherwise GuardDuty
# service-creates one and the Terraform resource collides with it.

resource "aws_guardduty_detector" "this" {
  count = var.create_guardduty_detector ? 1 : 0

  enable = true
}

resource "aws_guardduty_member" "this" {
  count    = var.enable_guardduty_membership ? 1 : 0
  provider = aws.security

  detector_id = var.security_detector_id
  account_id  = data.aws_caller_identity.this.account_id
  email       = var.guardduty_member_email
  invite      = false

  # The API needs email only at CreateMembers time and never returns it on
  # reads (invite drifts too) — without this, every refresh would force a
  # replacement that org-managed members cannot even execute.
  lifecycle {
    ignore_changes = [email, invite]
  }

  depends_on = [aws_guardduty_detector.this]
}

# Same cost guard as on the admin detector: every optional protection plan
# stays explicitly disabled. Once an account is a member, only the delegated
# admin may manage its detector features (the account itself gets
# "member accounts cannot manage specified resources or properties"), so
# these are admin-side resources and must run after the association.
# CreateDetector enables some paid plans by default — this corrects that.
# RUNTIME_MONITORING echoes its agent-management sub-features back from the
# API and the provider compares them as an ordered list; the order below is
# the API's (differs from the admin-detector one in security-central).
locals {
  member_runtime_monitoring_agents = [
    "EKS_ADDON_MANAGEMENT",
    "ECS_FARGATE_AGENT_MANAGEMENT",
    "EC2_AGENT_MANAGEMENT",
  ]
}

resource "aws_guardduty_member_detector_feature" "this" {
  for_each = var.enable_guardduty_membership ? toset(var.guardduty_disabled_features) : []
  provider = aws.security

  detector_id = var.security_detector_id
  account_id  = data.aws_caller_identity.this.account_id
  name        = each.value
  status      = "DISABLED"

  dynamic "additional_configuration" {
    for_each = each.value == "RUNTIME_MONITORING" ? local.member_runtime_monitoring_agents : []

    content {
      name   = additional_configuration.value
      status = "DISABLED"
    }
  }

  depends_on = [aws_guardduty_member.this]
}

provider "aws" {
  region  = "eu-west-1"
  profile = "lab-mgmt-admin"

  default_tags {
    tags = {
      Application = "landing-zone"
      Environment = "management"
      Owner       = "platform"
      ManagedBy   = "terraform"
      Lifecycle   = "permanent"
    }
  }
}

resource "aws_organizations_organization" "this" {
  feature_set = "ALL"

  # Keep this list exhaustive: delegation resources (GuardDuty admin account,
  # RegisterDelegatedAdministrator) can enable trusted access out-of-band, and
  # any principal missing here would then show up as a perpetual plan diff.
  aws_service_access_principals = [
    "access-analyzer.amazonaws.com",
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "guardduty.amazonaws.com",
    "iam.amazonaws.com",
    "sso.amazonaws.com",
  ]

  enabled_policy_types = [
    "SERVICE_CONTROL_POLICY",
  ]
}

# Centralized root access: member accounts keep no local root credentials;
# root-only tasks run as short-lived sessions from the management account.
resource "aws_iam_organizations_features" "this" {
  enabled_features = [
    "RootCredentialsManagement",
    "RootSessions",
  ]

  depends_on = [aws_organizations_organization.this]
}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "workloads"
  parent_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_organizational_unit" "security" {
  name      = "security"
  parent_id = aws_organizations_organization.this.roots[0].id
}

# Account emails and names are immutable in practice: changing either forces
# account replacement, which closes the account (90-day quota hold) and burns
# the email alias forever. prevent_destroy makes any such plan hard-fail.

resource "aws_organizations_account" "security" {
  name      = "lab-security"
  email     = var.account_emails["security"]
  parent_id = aws_organizations_organizational_unit.security.id
  role_name = "OrganizationAccountAccessRole"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_organizations_account" "shared" {
  name      = "lab-shared"
  email     = var.account_emails["shared"]
  parent_id = aws_organizations_organizational_unit.workloads.id
  role_name = "OrganizationAccountAccessRole"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_organizations_account" "dev" {
  name      = "lab-dev"
  email     = var.account_emails["dev"]
  parent_id = aws_organizations_organizational_unit.workloads.id
  role_name = "OrganizationAccountAccessRole"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_organizations_account" "prod" {
  name      = "lab-prod"
  email     = var.account_emails["prod"]
  parent_id = aws_organizations_organizational_unit.workloads.id
  role_name = "OrganizationAccountAccessRole"

  lifecycle {
    prevent_destroy = true
  }
}

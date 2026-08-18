# Default provider: the security account (delegated admin for GuardDuty,
# Config and Access Analyzer). The aliased provider stays in management —
# needed only for resources that must be owned by the management account
# (the organization trail).

provider "aws" {
  region  = "eu-west-1"
  profile = "lab-mgmt-admin"

  assume_role {
    role_arn = "arn:aws:iam::804402640774:role/OrganizationAccountAccessRole"
  }

  default_tags {
    tags = {
      Application = "landing-zone"
      Environment = "security"
      Owner       = "platform"
      ManagedBy   = "terraform"
      Lifecycle   = "permanent"
    }
  }
}

provider "aws" {
  alias   = "management"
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

data "aws_organizations_organization" "this" {
  provider = aws.management
}

module "security_central" {
  source = "../../modules/security-central"

  providers = {
    aws            = aws
    aws.management = aws.management
  }

  organization_id       = data.aws_organizations_organization.this.id
  management_account_id = data.aws_organizations_organization.this.master_account_id
  member_account_ids    = [for a in data.aws_organizations_organization.this.non_master_accounts : a.id]
}

# The security account gets the same per-account baseline as everyone else,
# minus GuardDuty: its detector is managed in security-central and it is the
# admin, not a member.
module "account_baseline" {
  source = "../../modules/account-baseline"

  providers = {
    aws          = aws
    aws.security = aws
  }

  config_bucket               = module.security_central.config_bucket
  security_detector_id        = module.security_central.security_detector_id
  create_guardduty_detector   = false
  enable_guardduty_membership = false
}

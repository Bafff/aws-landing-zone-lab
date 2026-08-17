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
}

provider "aws" {
  alias   = "management"
  region  = "eu-west-1"
  profile = "lab-mgmt-admin"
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

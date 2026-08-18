provider "aws" {
  region  = "eu-west-1"
  profile = "lab-mgmt-admin"

  assume_role {
    role_arn = "arn:aws:iam::892278726999:role/OrganizationAccountAccessRole"
  }

  default_tags {
    tags = {
      Application = "landing-zone"
      Environment = "shared"
      Owner       = "platform"
      ManagedBy   = "terraform"
      Lifecycle   = "permanent"
    }
  }
}

provider "aws" {
  alias   = "security"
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

# Central log destinations and the admin detector come from the security
# baseline root's outputs.
data "terraform_remote_state" "security_baseline" {
  backend = "s3"

  config = {
    bucket  = "lab-tf-state-892278726999"
    key     = "02-baseline/security/terraform.tfstate"
    region  = "eu-west-1"
    profile = "lab-mgmt-admin"
    assume_role = {
      role_arn = "arn:aws:iam::892278726999:role/OrganizationAccountAccessRole"
    }
  }
}

module "account_baseline" {
  source = "../../modules/account-baseline"

  providers = {
    aws          = aws
    aws.security = aws.security
  }

  config_bucket          = data.terraform_remote_state.security_baseline.outputs.config_bucket
  security_detector_id   = data.terraform_remote_state.security_baseline.outputs.security_detector_id
  guardduty_member_email = var.guardduty_member_email
}

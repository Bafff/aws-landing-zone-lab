terraform {
  backend "s3" {
    bucket  = "lab-tf-state-892278726999"
    key     = "02-baseline/security/terraform.tfstate"
    region  = "eu-west-1"
    profile = "lab-mgmt-admin"
    assume_role = {
      role_arn = "arn:aws:iam::892278726999:role/OrganizationAccountAccessRole"
    }
    use_lockfile = true
  }
}

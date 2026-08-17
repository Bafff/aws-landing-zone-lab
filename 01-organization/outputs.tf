output "organization_id" {
  description = "ID of the AWS Organization"
  value       = aws_organizations_organization.this.id
}

output "workloads_ou_id" {
  description = "ID of the workloads organizational unit"
  value       = aws_organizations_organizational_unit.workloads.id
}

output "security_ou_id" {
  description = "ID of the security organizational unit"
  value       = aws_organizations_organizational_unit.security.id
}

output "account_ids" {
  description = "Map of member account names to account IDs"
  value = {
    security = aws_organizations_account.security.id
    shared   = aws_organizations_account.shared.id
    dev      = aws_organizations_account.dev.id
    prod     = aws_organizations_account.prod.id
  }
}

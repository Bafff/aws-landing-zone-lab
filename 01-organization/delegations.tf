# Security-services administration is delegated to the security account: it
# owns the GuardDuty organization, the Config aggregator and Access Analyzer.
# The organization CloudTrail stays owned by management, so CloudTrail needs
# no delegation. Designating the GuardDuty admin also auto-creates a detector
# in the security account; 02-baseline must not create a second one there.

resource "aws_guardduty_organization_admin_account" "security" {
  admin_account_id = aws_organizations_account.security.id

  depends_on = [aws_organizations_organization.this]
}

resource "aws_organizations_delegated_administrator" "config" {
  account_id        = aws_organizations_account.security.id
  service_principal = "config.amazonaws.com"

  depends_on = [aws_organizations_organization.this]
}

resource "aws_organizations_delegated_administrator" "access_analyzer" {
  account_id        = aws_organizations_account.security.id
  service_principal = "access-analyzer.amazonaws.com"

  depends_on = [aws_organizations_organization.this]
}

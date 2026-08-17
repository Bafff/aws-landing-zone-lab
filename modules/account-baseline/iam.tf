# External-access analyzer is free; the unused-access tier ($0.20/role/month)
# is deliberately not enabled.
resource "aws_accessanalyzer_analyzer" "external" {
  analyzer_name = "external-access"
  type          = "ACCOUNT"
}

# No IAM users with passwords exist in this lab (SSO only); the policy is
# baseline hygiene set before any user could appear, not after.
resource "aws_iam_account_password_policy" "this" {
  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  password_reuse_prevention      = 24
}

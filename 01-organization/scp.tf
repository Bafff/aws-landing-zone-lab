# Region deny is attached to both OUs as one shared policy, so the region
# rules cannot diverge between them. The management account is exempt from
# SCPs by design. Security tooling keeps working under this SCP: CloudTrail,
# Config and GuardDuty operate via service principals and service-linked
# roles, which SCPs do not affect.

resource "aws_organizations_policy" "region_deny" {
  name        = "region-deny"
  description = "Deny all regional actions outside eu-west-1 (global services exempt)"
  type        = "SERVICE_CONTROL_POLICY"
  content     = file("${path.module}/../policies/scp-region-deny.json")
}

resource "aws_organizations_policy_attachment" "region_deny_workloads" {
  policy_id = aws_organizations_policy.region_deny.id
  target_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy_attachment" "region_deny_security" {
  policy_id = aws_organizations_policy.region_deny.id
  target_id = aws_organizations_organizational_unit.security.id
}

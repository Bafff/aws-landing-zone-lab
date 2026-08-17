# Region deny is attached to the workloads OU only: the management account is
# exempt from SCPs by design, and the security OU is left unrestricted until
# session 2 decides its baseline.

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

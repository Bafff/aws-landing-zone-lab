# ADR-0002: Plain Organizations + Terraform instead of Control Tower / LZA

- Status: accepted
- Date: 2026-08-16

## Context

A multi-account foundation can be built three ways: AWS Control Tower,
Landing Zone Accelerator (LZA), or directly — AWS Organizations managed by
Terraform. A choice was needed for an organization of five accounts
(management + security, shared, dev, prod) with a region-deny SCP and
Identity Center.

## Decision

The organization is built directly: `aws_organizations_*` resources in
Terraform, without Control Tower or LZA.

Reasons:

1. **Transparency.** Control Tower deploys dozens of objects (roles,
   StackSets, Config rules, SCPs) as a black box; in this infrastructure
   every created object must be visible in code and explainable.
2. **Imposed structure.** CT dictates its own OUs (Security, Sandbox) and
   its own accounts (Audit, Log Archive); we need our own structure —
   `workloads` (shared, dev, prod) and `security` (security).
3. **Conflict with Terraform management.** Resources created and drift-managed
   by CT cannot be fully managed in Terraform: two owners over the same
   objects produce perpetual drift.
4. **Cost.** CT enables an organizational AWS Config with its own rule set;
   every recorded configuration item is billed. Baseline services are enabled
   later, selectively and deliberately.

The honest price of opting out: CT would have provided ready-made guardrails
for free (a vetted set of SCPs/detective controls), Account Factory for
standardized account creation, and a compliance dashboard. At the scale of
five static accounts these benefits do not outweigh the loss of transparency.

## OU placement

`dev` and `prod` live in the `workloads` OU; `security` lives in the
`security` OU. **`shared` is placed in `workloads`** (decision 2026-08-16):
this way the region-deny SCP constrains it too. The state bucket lives in
eu-west-1 and global services are exempted from the SCP via `NotAction` —
the restriction interferes with nothing in shared, while the account does
not remain outside the regional policy.

## Consequences

- Every guardrail is added manually and deliberately (the region-deny SCP is
  the first); there is no ready-made control library.
- Account creation is an `aws_organizations_account` with manual plan review
  (email and name are immutable; replacement means closing the account).
- Organizational services (CloudTrail, Config, GuardDuty) are enabled one by
  one via trusted access + delegated administrator, not as a CT bundle.

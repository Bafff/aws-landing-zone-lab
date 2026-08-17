# ADR-0003: Instance configuration is not stored in the repository

- Status: accepted
- Date: 2026-08-17

## Context

The repository is public. The infrastructure code is portable and fit for
publication, but the concrete installation contains values that must not or
need not be published: account root emails (root-access recovery addresses —
a direct phishing and takeover vector) and, over time, other identifying
parameters.

At the same time, AWS account IDs are not considered secret (AWS publishes
its own IDs in documentation) and stay in code where that simplifies
configuration (backend blocks, role ARNs).

## Decision

1. **Code describes the mechanism, variables describe the installation.**
   Everything instance-specific and sensitive is passed via Terraform
   variables; values live in `terraform.tfvars`, which is excluded from
   version control.
2. **`terraform.tfvars.example`** with placeholders is committed as the
   contract: the operator copies it to `terraform.tfvars` and fills in real
   values.
3. **CI receives values from pipeline secrets** (`TF_VAR_*` / secret
   variables), not from the repository.
4. **Actual secrets** (passwords, keys, tokens) are not stored in variables
   either: code references them via Secrets Manager / SSM SecureString, and
   the values never enter git at all.

## Consequences

- A fresh clone does not apply without a populated `terraform.tfvars` — this
  is a deliberate barrier, not a defect.
- Variable values still end up in the Terraform state; the state bucket is
  private, versioned, and encrypted — that is its existing contract.
- First consumers: `01-organization` (`account_emails`). New
  instance-specific values follow the same pattern.

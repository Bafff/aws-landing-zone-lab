# ADR-0001: Billing baseline — budget does not rely on credits

- Status: accepted
- Date: 2026-08-13

## Context

AWS grants promotional credits to new customers, but creating an organization
or joining one immediately voids the account's credits and moves it to the
Paid Plan. Every account in this infrastructure lives inside an organization,
so the financial model cannot be built on credits.

## Decision

1. **The budget assumes zero credits.** Cost projections do not rely on
   promotional credits or free plans; always-free limits are treated as a
   pool shared across the organization, not granted per account.
2. **The management account starts on the Paid Plan:** a Free Plan account
   would be force-upgraded when the organization is created and is limited
   in the set of available services.
3. **Cost control is mechanical:** a ladder of actual-cost budgets
   ($5/10/20/30) plus a $1 canary budget that any leak trips within a day
   or two; teardown discipline at the end of every working iteration.

## Consequences

- Forecasted budgets and Anomaly Detection are useless in a fresh
  organization (no history) — for the first weeks only actual-cost
  thresholds work.
- Usage budgets for specific expensive resources (NAT, EKS, public IPv4)
  are added as billing history accumulates.

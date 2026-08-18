# Tagging strategy

Every taggable resource in the organization carries five mandatory tags. They
answer, for any resource found in any account: what is it part of, where does
it run, who answers for it, what manages it, and whether it may outlive a
session.

## Mandatory tags

| Key | Values | Meaning |
|-----|--------|---------|
| `Application` | `landing-zone`, or an application name (`orders`, `web`) | The application or platform component the resource belongs to. Foundation layers (`00`-`02`) use `landing-zone`. |
| `Environment` | `management`, `security`, `shared`, `dev`, `prod` | The account the resource lives in. Matches the account short name. |
| `Owner` | `platform`, `orders` | The role accountable for the resource. Role names, never personal identifiers. |
| `ManagedBy` | `terraform` | Provenance. Anything without `ManagedBy = terraform` was created by hand and is a cleanup candidate. |
| `Lifecycle` | `permanent`, `ephemeral` | `permanent` survives teardown; `ephemeral` must be gone after every session. Inventory checks key off this tag. |

## How tags are applied

- Each root composition sets all five tags in the `default_tags` block of every
  `provider "aws"` configuration, **including provider aliases** — an alias
  targets a different account, so its `Environment` differs.
- A resource overrides `Application`, `Owner` or `Lifecycle` at the resource
  level only when it genuinely differs from the root's default (for example, an
  ephemeral experiment inside a permanent layer). `Environment` and `ManagedBy`
  are never overridden.
- Tag keys and values are case-sensitive; use the exact spellings above.

## Cost allocation

All five keys are activated as cost allocation tags in the management account,
which makes them usable as Cost Explorer dimensions. Two delays apply: a key
becomes activatable only after it has appeared in billing data (up to 24 hours
after the first tagged resource exists), and activation itself takes up to
another 24 hours to reach Cost Explorer.

## Limits

Tags are not a security boundary in this scheme: access control by tag
(`aws:RequestTag` / `aws:ResourceTag` conditions) is a separate mechanism with
its own policy work per service. Some resource types do not support tags at
all; they are exempt from this standard rather than worked around.

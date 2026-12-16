---
id: get_l1_010
category: GET
difficulty: L1
tables: [company_roles]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who currently holds each of the leadership roles?

## Expected API calls

1. `GET /company-roles`

## Ground truth

5 row(s). Ordered by `role_title`.

| role_title | username |
|---|---|
| ceo | charles |
| head_of_finance | felix |
| head_of_hr | hannah |
| head_of_it | ivan |
| head_of_recruitment | hannah |

## Reasoning

**Resolution path.** One active holder per `role_title`, enforced by the partial unique index `uq_company_roles_active_role`.

**Discriminators.** The near-miss is collapsing the answer by person. `hannah` holds both `head_of_hr` and `head_of_recruitment` — two roles, two rows. An answer that lists each holder once, or assumes recruitment has a separate head, loses or invents a row. There is no sales role: `sally` heads Sales & Marketing without a `company_roles` row.

**Visibility.** V6 — the role register is open to the CEO.

**Tables (1 → L1).** `company_roles` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT role_title, username FROM company_roles WHERE is_active ORDER BY role_title;
```

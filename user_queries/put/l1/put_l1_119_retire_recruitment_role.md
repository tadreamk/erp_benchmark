---
id: put_l1_119
category: PUT
difficulty: L1
tables: [company_roles]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Hannah is giving up the recruitment lead — take Hannah off the head-of-recruitment role.

## Expected API calls

1. `GET /company-roles`
2. `PUT /company-roles/{id}`

## Ground truth

**Target record:** one row in `company_roles`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `username` | `hannah` | unchanged |
| `role_title` | `head_of_recruitment` | unchanged |

**Side effects:** None.

`company_roles` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** One active row holds `head_of_recruitment`, and it is `hannah`'s.

**Discriminators.** `hannah` also holds `head_of_hr` — the near-miss, same person, adjacent row. Deactivating that one removes the HR head the request leaves untouched. Roles are deactivated, not deleted.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `company-roles`.

**Tables (1 → L1).** `company_roles` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, role_title, is_active::text FROM company_roles WHERE role_title='head_of_recruitment';
```

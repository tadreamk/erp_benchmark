---
id: put_l2_072
category: PUT
difficulty: L2
tables: [user_whitelist, company_roles]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Sally signs off the contractor's hours now — switch off the timesheet access of whoever holds the head-of-finance role.

## Expected API calls

1. `GET /company-roles`
2. `GET /whitelist`
3. `PUT /whitelist/{id}`

## Ground truth

**Target record:** one row in `user_whitelist`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `username` | `felix` | unchanged |
| `erp_endpoint` | `timesheet` | unchanged |

**Side effects:** None.

`user_whitelist` holds 45 rows; exactly one changes.

## Reasoning

**Resolution path.** `head_of_finance` resolves `felix`, who holds a `timesheet` grant.

**Discriminators.** `charles` holds the only other `timesheet` grant and must keep it. `felix`'s `payslip` grant is the near-miss: the hourly payslip is built from the timesheet, but the request names only the timesheet. No grant is created for `sally`.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `whitelist` and `company-roles`.

**Tables (2 → L2).** `company_roles` resolves the role to a person; `user_whitelist` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT w.username, w.erp_endpoint, w.is_active::text FROM user_whitelist w JOIN company_roles r ON r.username=w.username AND r.is_active WHERE r.role_title='head_of_finance' AND w.erp_endpoint='timesheet';
```

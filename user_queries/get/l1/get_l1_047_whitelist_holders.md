---
id: get_l1_047
category: GET
difficulty: L1
tables: [user_whitelist]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who has access to the payroll section?

## Expected API calls

1. `GET /whitelist`

## Ground truth

2 row(s). Ordered by `username`.

| username |
|---|
| charles |
| felix |

## Reasoning

**Resolution path.** A grant is a row in `user_whitelist` for that endpoint with `is_active = true`.

**Discriminators.** `felix` holds `payslip` as Head of Finance; `charles` holds it because the CEO holds everything. The near-miss is `hannah` — head of HR with `contracts`, which carries salaries and is payroll-adjacent, but holds no `payslip` grant.

**Visibility.** V6 — `charles` holds `whitelist`, the endpoint that governs all the others.

**Tables (1 → L1).** `user_whitelist` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM user_whitelist WHERE erp_endpoint='payslip' AND is_active ORDER BY username;
```

---
id: get_l1_105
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

Who has access to the reimbursement section?

## Expected API calls

1. `GET /whitelist`

## Ground truth

2 row(s). Ordered by `username`.

| username |
|---|
| charles |
| felix |

## Reasoning

**Resolution path.** One active grant row per user for the `reimbursement` endpoint.

**Discriminators.** Managers approve their reports' claims — `ivan` and `sally` appear as approvers on reimbursement rows — but approving through the workflow is not a whitelist grant. Neither holds `reimbursement`. `felix`'s `expense-management` grant is a neighbouring route, not this one.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (1 → L1).** `user_whitelist` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM user_whitelist WHERE erp_endpoint='reimbursement' AND is_active ORDER BY username;
```

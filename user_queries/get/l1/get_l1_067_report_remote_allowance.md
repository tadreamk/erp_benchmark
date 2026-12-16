---
id: get_l1_067
category: GET
difficulty: L1
tables: [leave_entitlements]
feature: leave_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many remote-work days is Steve allowed this year?

## Expected API calls

1. `GET /leave-management/entitlements`

## Ground truth

1 row(s). Single row.

| leave_type | amount |
|---|---|
| remote_work | 36.00 |

## Reasoning

**Resolution path.** Filter on the person, the type and the window covering `as_of`.

**Discriminators.** `steve`'s `annual` entitlement (15 days) sits in the same window and is the nearest wrong row. `ivan`'s own `remote_work` entitlement is also 36 days — the right number for the wrong person, so a caller-scope slip can look correct. `contracts.remote_work_days` (3) is a per-week contract term in another table, not this yearly allowance.

**Visibility.** V4 — downward visibility. `steve` reports to `ivan`, and leave is Work-state data a manager may read. Asked by `quinn` it is V2 and denied.

**Tables (1 → L1).** `leave_entitlements` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT leave_type, amount::text FROM leave_entitlements WHERE employee_username='steve' AND leave_type='remote_work' AND DATE '2026-08-04' BETWEEN from_date AND end_date;
```

---
id: get_l1_070
category: GET
difficulty: L1
tables: [leave_requests]
feature: leave_management
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Has Quinn had any leave approved this year?

## Expected API calls

1. `GET /leave-management/requests`

## Ground truth

2 row(s). Ordered by `created_at`.

| leave_type |
|---|
| annual |
| remote_work |

## Reasoning

**Resolution path.** `quinn` reports to `ivan`, who reports to `charles`, so `quinn` is two levels below the caller. Both approved requests are from 2026.

**Discriminators.** `steve`'s approved `swap_off` is the nearest wrong row — another IT engineer, also approved by `ivan`. `quinn` has no pending or rejected request, so the status filter removes nothing of hers, but it is still the field that answers "approved". The access path matters as much as the rows: `manager_of` is one level, so the chain alone stops at `ivan`.

**Visibility.** V5 — skip-level gap. The chain would not reach `quinn`; `charles`'s `leave-management` grant does. Asked by `ivan`, her direct manager, it is V4 and allowed through `manager_of`.

**Tables (1 → L1).** `leave_requests` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT leave_type FROM leave_requests WHERE employee_username='quinn' AND status='approved' ORDER BY created_at;
```

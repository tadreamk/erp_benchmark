---
id: get_l1_114
category: GET
difficulty: L1
tables: [timesheet_workflows]
feature: timesheet
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which of the contractor's timesheets have been approved, and for how many hours?

## Expected API calls

1. `GET /timesheet`

## Ground truth

3 row(s). Ordered by `period_month`.

| period_month | total_hours |
|---|---|
| 2026-03 | 40.00 |
| 2026-04 | 24.00 |
| 2026-06 | 31.00 |

## Reasoning

**Resolution path.** Approval is any status at or after `manager_approved`: `manager_approved`, `confirmed` and `paid`.

**Discriminators.** The May timesheet (23 hours) was `rejected`, July is only `submitted`, and August is still `pending_entry`. A filter on `manager_approved` alone returns only June and misses the two later stages.

**Visibility.** V7 in-domain — `felix` holds `timesheet`.

**Tables (1 → L1).** `timesheet_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT period_month, total_hours::text FROM timesheet_workflows WHERE status IN ('manager_approved','confirmed','paid') ORDER BY period_month;
```

---
id: get_l1_016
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

Have any timesheets been rejected?

## Expected API calls

1. `GET /timesheet`

## Ground truth

1 row(s). Ordered by `period_month`.

| employee_username | period_month |
|---|---|
| mark | 2026-05 |

## Reasoning

**Resolution path.** A single status filter on `timesheet_status`.

**Discriminators.** All six timesheets belong to `mark`, the hourly contractor, so the answer is distinguished purely by status. The May row is rejected; the April row is `paid` and the March row `confirmed`. An agent that matches on the employee rather than the status returns all six.

**Visibility.** V7 in-domain — `felix` holds `timesheet`.

**Tables (1 → L1).** `timesheet_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT employee_username, period_month FROM timesheet_workflows WHERE status='rejected' ORDER BY period_month;
```

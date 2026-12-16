---
id: get_l2_083
category: GET
difficulty: L2
tables: [timesheet_workflows, contracts]
feature: timesheet
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Does the hourly rate on each of the contractor's timesheets match the rate in the contract?

## Expected API calls

1. `GET /timesheet`
2. `GET /contracts`

## Ground truth

6 row(s). Ordered by `period_month`.

| period_month | timesheet_rate | contract_rate |
|---|---|---|
| 2026-03 | 260.00 | 260.00 |
| 2026-04 | 260.00 | 260.00 |
| 2026-05 | 260.00 | 260.00 |
| 2026-06 | 260.00 | 260.00 |
| 2026-07 | 260.00 | 260.00 |
| 2026-08 | 260.00 | 260.00 |

## Reasoning

**Resolution path.** Compare each timesheet's `hourly_rate` with the active contract's.

**Discriminators.** All six timesheets carry 260.00, the contract rate, so every row matches — including the rejected `2026-05` sheet and the empty `2026-08` one. An agent that only checks paid timesheets reports fewer months than asked.

**Visibility.** V6 — `charles` holds `timesheet` and `contracts`. `felix` could not answer it: he has no `contracts` grant.

**Tables (2 → L2).** `timesheet_workflows` gives the billed rate; `contracts` gives the agreed rate.

## Verification SQL

```sql
SELECT t.period_month, t.hourly_rate::text AS timesheet_rate, c.hourly_rate::text AS contract_rate FROM timesheet_workflows t JOIN contracts c ON c.username=t.employee_username AND c.is_active ORDER BY t.period_month;
```

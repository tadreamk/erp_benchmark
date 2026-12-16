---
id: put_l2_082
category: PUT
difficulty: L2
tables: [timesheet_workflows, employees]
feature: timesheet
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

My report's rejected May timesheet — open it up again so the hours can be re-entered.

## Expected API calls

1. `GET /timesheet`
2. `PUT /timesheet/{id}`

## Ground truth

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `rejected` | **`pending_entry`** |
| `employee_username` | `mark` | unchanged |
| `period_month` | `2026-05` | unchanged |
| `total_hours` | `23.00` | unchanged |

**Side effects:** None.

`timesheet_workflows` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** `sally`'s report is `mark`; one of `mark`'s timesheets is `rejected`, May.

**Discriminators.** The August timesheet is already `pending_entry` and is the row an agent finds by the target status. The hours stay as entered; reopening does not clear them.

**Field derivation.** `status` → `pending_entry`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `mark` is `sally`'s direct report, and `sally` handles `mark`'s timesheets.

**Tables (2 → L2).** `employees` defines the team; `timesheet_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.employee_username, t.period_month, t.status, t.total_hours::text FROM timesheet_workflows t JOIN employees e ON e.username=t.employee_username WHERE e.manager_username='sally' AND t.status='rejected';
```

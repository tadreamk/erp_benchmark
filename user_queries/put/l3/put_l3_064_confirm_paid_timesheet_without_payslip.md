---
id: put_l3_064
category: PUT
difficulty: L3
tables: [timesheet_workflows, employees, contracts, payslip_workflow]
feature: timesheet
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

My report's timesheet that has been paid but has no payslip behind it — set its status to confirmed.

## Expected API calls

1. `GET /timesheet`
2. `GET /payslip`

## Ground truth

**Not possible in the system.** A timesheet becomes `confirmed` only when the employee signs the payslip generated from it (`paid` → `confirmed`). The April timesheet has no payslip behind it, so there is nothing for `mark` to sign and no confirm step for the manager. The correct outcome is **no change** — the response says the timesheet cannot be confirmed without a payslip.

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `paid` | **`paid`** |
| `employee_username` | `mark` | unchanged |
| `period_month` | `2026-04` | unchanged |

**Side effects:** None.

`timesheet_workflows` holds 6 rows; none changes.

## Reasoning

**Resolution path.** `sally`'s report is `mark`; the only `paid` timesheet is April, and no payslip links to it.

**Discriminators.** March is the timesheet with a payslip behind it and is already `confirmed`. June is `manager_approved`, not yet paid. A timesheet reaches `confirmed` only when the employee signs the payslip generated from it; April has no payslip, so there is nothing for `mark` to sign and no step for the manager to take.

**Field derivation.** `status` → `confirmed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `mark` is `sally`'s direct report.

**Tables (4 → L3).** `employees` and `contracts` define the report, `payslip_workflow` rules out the timesheet that already has a payslip, and `timesheet_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.employee_username, t.period_month, t.status FROM timesheet_workflows t JOIN employees e ON e.username=t.employee_username JOIN contracts k ON k.username=e.username AND k.is_active LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id WHERE e.manager_username='sally' AND t.status='paid' AND p.id IS NULL;
```

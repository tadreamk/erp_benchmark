---
id: put_l3_052
category: PUT
difficulty: L3
tables: [contracts, timesheet_workflows, employees, payslip_workflow]
feature: employee
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Raise the hourly rate to 280 on the contract of the person whose timesheets Sally approves.

## Expected API calls

1. `GET /timesheet`
2. `GET /employees`
3. `GET /contracts`
4. `PUT /contracts/{id}`

## Ground truth

**Target record:** one row in `contracts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `hourly_rate` | `260.00` | **`280.00`** |
| `username` | `mark` | unchanged |
| `position` | `Sales & Marketing Executive (Contract)` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None. Past timesheets and the March payslip keep the old rate.

`contracts` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** `sally` approved three timesheets, all `mark`'s; `mark`'s active contract is hourly at 260.

**Discriminators.** Each timesheet also carries an `hourly_rate` of 260, and the March payslip was built from one of them. Those rows record what was paid at the time and must not change — the request names the contract. `sally` has no other report whose timesheets need approving.

**Field derivation.** `hourly_rate` → `280.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V5 — skip-level: `mark` reports to `sally`, who reports to `charles`. The access comes from `charles`'s `contracts` grant; Compensation-tier data is closed to `sally` in any case.

**Tables (4 → L3).** `timesheet_workflows` and `employees` identify who `sally` approves for, `payslip_workflow` confirms the rate was already used for pay, and `contracts` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT DISTINCT k.username, k.position, k.hourly_rate::text, k.is_active::text FROM contracts k JOIN timesheet_workflows t ON t.employee_username=k.username JOIN employees e ON e.username=k.username LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id WHERE t.approved_by_username='sally' AND k.is_active;
```

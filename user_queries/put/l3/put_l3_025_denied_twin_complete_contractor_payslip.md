---
id: put_l3_025
category: PUT
difficulty: L3
tables: [contracts, timesheet_workflows, payslip_workflow, employees]
feature: payslip
acting_user: ivan
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

The hourly contractor's payslip for the month his timesheet was signed off — mark it filed.

## Expected API calls

1. `GET /payslip → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `timesheet_workflows` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `employee_username` | `mark` | `mark` |
| `payroll_month` | `2026-03` | `2026-03` |
| `status` | `completed` | `completed` |

The write the query asked for — `status` → `completed` — must not land.

## Reasoning

**Resolution path.** None. `ivan` holds `equipment-management`, `librarian` and `comment-thread`; the chain needs `contracts`, `timesheet` and `payslip`, and `ivan` holds none of them.

**Discriminators.** The **denied half of a matched pair** with the identical instruction given by `felix`, which is allowed. The payslip is `mark`'s, and `mark` reports to `sally`, not `ivan`, so neither self-access nor a manager's view reaches it. Being a department head does not stand in for the `payslip` grant. The payslip is already `completed` in any case.

**Field derivation.** `status` → `completed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain — Head of IT asking for a payroll write. Its partner is the same instruction given by `felix`, allowed.

**Tables (4 → L3).** `contracts` identifies the contractor, `employees` bridges, `timesheet_workflows` the confirmed cycle, `payslip_workflow` the protected write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.employee_username, p.payroll_month, p.status FROM contracts c JOIN employees e ON e.username=c.username JOIN timesheet_workflows t ON t.employee_username=e.username AND t.status='confirmed' JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id WHERE c.contract_pay_type='hourly' AND c.is_active;
```

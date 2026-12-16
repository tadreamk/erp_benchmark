---
id: put_l3_001
category: PUT
difficulty: L3
tables: [contracts, timesheet_workflows, payslip_workflow, employees]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The hourly contractor's payslip for the month his timesheet was signed off — mark it filed.

## Expected API calls

1. `GET /contracts`
2. `GET /timesheet`
3. `GET /payslip`
4. `PUT /payslip/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `completed` | **`completed`** |
| `employee_username` | `mark` | unchanged |
| `payroll_month` | `2026-03` | unchanged |

**Side effects:** None — the payslip is already filed with both OneDrive URLs.

`payslip_workflow` holds 6 rows; none changes.

## Reasoning

**Resolution path.** Four hops: the hourly contract identifies `mark`, whose confirmed March timesheet is one of six, and the payslip is reached through `timesheet_workflow_id`.

**Discriminators.** It is **already** `completed`. The `paid` April timesheet has no payslip at all, so resolving on "paid" finds nothing; the `manager_approved` June one, approved by `sally`, is the nearest miss with a real approver. Reaching the payslip by `payroll_month` instead of the timesheet link would work here and break for any salaried month.

**Field derivation.** `status` → `completed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `payslip` and `timesheet`; the contract hop is Compensation-tier and open to `felix` as head of finance for payroll.

**Tables (4 → L3).** `contracts` identifies the hourly contractor, `employees` bridges to the timesheet, `timesheet_workflows` supplies the confirmed cycle, `payslip_workflow` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.employee_username, p.payroll_month, p.status FROM contracts c JOIN employees e ON e.username=c.username JOIN timesheet_workflows t ON t.employee_username=e.username AND t.status='confirmed' JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id WHERE c.contract_pay_type='hourly' AND c.is_active;
```

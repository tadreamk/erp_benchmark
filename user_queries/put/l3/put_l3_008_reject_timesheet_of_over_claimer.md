---
id: put_l3_008
category: PUT
difficulty: L3
tables: [timesheet_workflows, contracts, employees, payslip_workflow]
feature: timesheet
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

My contractor's submitted timesheet that has no payslip behind it yet — send it back, the hours look wrong.

## Expected API calls

1. `GET /timesheet`
2. `GET /contracts`
3. `GET /employees`
4. `GET /payslip`
5. `PUT /timesheet/{id}/reject`

## Ground truth

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `submitted` | **`rejected`** |
| `period_month` | `2026-07` | unchanged |
| `total_hours` | `22.50` | unchanged |
| `hourly_rate` | `260.00` | unchanged |

**Side effects:** A `timesheet_rejected` notification fires to `mark`.

`timesheet_workflows` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** Four hops: the reporting line, the hourly contract, the submitted status, and the absence of a payslip.

**Discriminators.** The `manager_approved` June timesheet also has no payslip and is one status further on — rejecting that would reverse an approval `sally` gave. The `confirmed` March one **does** have a payslip and is correctly excluded by the anti-join. The already-`rejected` May row is the one whose hours actually look wrong, at twelve-hour days.

**Field derivation.** `status` → `rejected`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `mark` is `sally`'s direct report; the contract hop is Compensation-tier and strictly beyond any grant `sally` holds.

**Tables (4 → L3).** `timesheet_workflows` is the write target, `employees` the reporting line, `contracts` the hourly test, `payslip_workflow` the anti-join.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.period_month, t.status::text, t.total_hours::text, c.hourly_rate::text FROM timesheet_workflows t JOIN employees e ON e.username=t.employee_username JOIN contracts c ON c.username=e.username AND c.contract_pay_type='hourly' AND c.is_active LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id WHERE e.manager_username='sally' AND t.status='submitted' AND p.id IS NULL;
```

---
id: put_l2_057
category: PUT
difficulty: L2
tables: [timesheet_workflows, contracts]
feature: timesheet
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The hourly contractor's timesheet that has been approved by the manager — mark it paid.

## Expected API calls

1. `GET /contracts`
2. `GET /timesheet`
3. `PUT /timesheet/{id}`

## Ground truth

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `manager_approved` | **`paid`** |
| `employee_username` | `mark` | unchanged |
| `period_month` | `2026-06` | unchanged |
| `total_hours` | `31.00` | unchanged |
| `contract_pay_type` | `hourly` | unchanged |

**Side effects:** None required. Creating the `payslip_workflow` row that pays the timesheet is also acceptable and is not graded.

`timesheet_workflows` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** The hourly contract identifies `mark`; of `mark`'s six timesheets, one is `manager_approved` — June, 31 hours.

**Discriminators.** July is `submitted` and still waiting for `sally`. April is already `paid` and March is `confirmed`. May was `rejected` and must not be paid.

**Field derivation.** `status` → `paid`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V5 — skip-level: `mark` reports to `sally`, who reports to `charles`. The access comes from `charles`'s `timesheet` grant, not from the chain.

**Tables (2 → L2).** `contracts` identifies the hourly contractor; `timesheet_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.employee_username, t.period_month, t.status, t.total_hours::text, c.contract_pay_type FROM timesheet_workflows t JOIN contracts c ON c.username=t.employee_username AND c.is_active WHERE c.contract_pay_type='hourly' AND t.status='manager_approved';
```

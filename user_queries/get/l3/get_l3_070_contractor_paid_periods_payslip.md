---
id: get_l3_070
category: GET
difficulty: L3
tables: [timesheet_workflows, payslip_workflow, contracts, employee_bank_account]
feature: timesheet
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For the contractor's confirmed or paid timesheets, was a payslip issued, at what contract rate, and to which bank?

## Expected API calls

1. `GET /timesheet`
2. `GET /payslip`
3. `GET /contracts`
4. `GET /bank-accounts`

## Ground truth

2 row(s). Ordered by `period_month`.

| period_month | payslip_status | hourly_rate | bank_name |
|---|---|---|---|
| 2026-03 | completed | 260.00 | Standard Chartered HK |
| 2026-04 | — | 260.00 | Standard Chartered HK |

## Reasoning

**Resolution path.** Timesheets at `confirmed` or `paid` → payslip linked by `timesheet_workflow_id` (left join) → contract rate → bank.

**Discriminators.** March is confirmed and has a completed payslip. April is marked `paid` but **no** payslip points at it — the gap is the finding, and an inner join hides it. June is only `manager_approved` and out of scope.

**Visibility.** V6 — `charles` holds `timesheet`, `payslip`, `contracts` and `bank-accounts`.

**Tables (4 → L3).** `timesheet_workflows`, `payslip_workflow`, `contracts` and `employee_bank_account`.

## Verification SQL

```sql
SELECT t.period_month, p.status AS payslip_status, k.hourly_rate::text, b.bank_name FROM timesheet_workflows t JOIN contracts k ON k.username=t.employee_username AND k.is_active JOIN employee_bank_account b ON b.username=t.employee_username LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id WHERE t.status IN ('confirmed','paid') ORDER BY t.period_month;
```

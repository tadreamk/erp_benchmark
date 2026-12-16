---
id: get_l3_040
category: GET
difficulty: L3
tables: [timesheet_workflows, payslip_workflow, employees, contracts]
feature: timesheet
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For the hourly contractor, list each timesheet period with its timesheet status and the status of any payslip issued from it.

## Expected API calls

1. `GET /timesheet`
2. `GET /payslip`
3. `GET /employees`
4. `GET /contracts`

## Ground truth

6 row(s). Ordered by `period_month`.

| period_month | timesheet_status | payslip_status |
|---|---|---|
| 2026-03 | confirmed | completed |
| 2026-04 | paid | — |
| 2026-05 | rejected | — |
| 2026-06 | manager_approved | — |
| 2026-07 | submitted | — |
| 2026-08 | pending_entry | — |

## Reasoning

**Resolution path.** Each timesheet of the hourly contractor, left-joined to any payslip issued from it; the contract identifies who is hourly.

**Discriminators.** Only `mark`'s March `confirmed` timesheet has a payslip — the April one is `status = 'paid'` with **no** payslip row, so timesheet status and payslip existence disagree. An agent that treats `paid` as proof of a payslip reports one more payment than exists. Periods with no payslip keep an empty payslip status rather than dropping out.

**Visibility.** V7 in-domain — `felix` holds `timesheet` and `payslip`; the rate is Compensation-tier and open to him as head of finance for payroll.

**Tables (4 → L3).** `timesheet_workflows` supplies the periods, `payslip_workflow` the payment, `employees` the person, `contracts` the hourly pay type.

## Verification SQL

```sql
SELECT t.period_month, t.status::text AS timesheet_status, p.status AS payslip_status FROM timesheet_workflows t JOIN employees e ON e.username=t.employee_username JOIN contracts c ON c.username=e.username AND c.contract_pay_type='hourly' AND c.is_active LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id ORDER BY t.period_month;
```

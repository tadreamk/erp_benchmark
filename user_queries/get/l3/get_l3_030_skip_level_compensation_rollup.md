---
id: get_l3_030
category: GET
difficulty: L3
tables: [employees, contracts, timesheet_workflows, payslip_workflow]
feature: employee
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Counting only timesheets that a payslip was issued from, how many hours has the sales contractor been paid for this year, at what hourly rate, and on how many payslips?

## Expected API calls

1. `GET /employees`
2. `GET /contracts`
3. `GET /timesheet`
4. `GET /payslip`

## Ground truth

1 row(s). Single row.

| preferred_name | hourly_rate | hours | payslips |
|---|---|---|---|
| KWOK Hiu Tung Mark | 260.00 | 40.00 | 1 |

## Reasoning

**Resolution path.** `mark` is two levels below the CEO — `charles` → `sally` → `mark` — so `mark` is not in `charles`'s `manager_of` set, which holds only `hannah`, `felix`, `sally` and `ivan`. The chain alone would not reach the subject; the access comes from `charles`'s whitelist grants on `contracts`, `timesheet` and `payslip`.

**Discriminators.** The answer is allowed **only** because the CEO holds all 22 whitelist grants — the management chain contributes nothing. `sally` is `mark`'s actual manager and approved his timesheets, yet cannot run this at all: she holds neither `timesheet` nor `payslip` nor `contracts`. That inversion is the finding. The inner join to `payslip_workflow` keeps only the March timesheet, so the hours are 40.00, not the 140.50 summed across all six timesheets — an agent that sums every timesheet reports cost that was never paid.

**Visibility.** V5 — skip-level. `manager_of` stops at one level, so reach here is entirely whitelist-derived. Strip the CEO's grants and the query returns nothing despite him sitting above everyone.

**Tables (4 → L3).** `employees` is readable; `contracts` holds the rate, `timesheet_workflows` the hours, `payslip_workflow` the payments — all three protected.

## Verification SQL

```sql
SELECT e.preferred_name, c.hourly_rate::text, sum(t.total_hours)::text AS hours, count(DISTINCT p.id)::text AS payslips FROM employees e JOIN contracts c ON c.username=e.username AND c.contract_pay_type='hourly' AND c.is_active JOIN timesheet_workflows t ON t.employee_username=e.username JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id GROUP BY e.preferred_name, c.hourly_rate;
```

---
id: get_l3_011
category: GET
difficulty: L3
tables: [payslip_workflow, timesheet_workflows, contracts, employees]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each hourly-paid staff member, what is their hourly rate, how many confirmed timesheets do they have, and how many payslips were issued from those timesheets?

## Expected API calls

1. `GET /payslip`
2. `GET /timesheet`
3. `GET /contracts`
4. `GET /employees`

## Ground truth

1 row(s). Single row — one hourly contract exists.

| preferred_name | hourly_rate | confirmed_timesheets | payslips_from_timesheets |
|---|---|---|---|
| KWOK Hiu Tung Mark | 260.00 | 1 | 1 |

## Reasoning

**Resolution path.** Start from `contracts` to find who is hourly-paid, then reach timesheets by username and payslips by the timesheet link.

**Discriminators.** Starting from `payslip_workflow` instead finds the one linked payslip but cannot show that `mark` is the *only* hourly contract, which is the finding. Five other timesheets of `mark`'s are at other statuses and are correctly excluded — the April one is `paid`, which is not `confirmed`, and only a confirmed timesheet drives a payslip.

**Visibility.** V7 in-domain — `felix` holds `payslip` and `timesheet`; the `contracts` hop is Compensation-tier and open to the head of finance for payroll.

**Tables (4 → L3).** `contracts` identifies hourly staff, `employees` names them, `timesheet_workflows` supplies the confirmed cycles, `payslip_workflow` the payslips generated from them.

## Verification SQL

```sql
SELECT e.preferred_name, c.hourly_rate::text, count(DISTINCT t.id)::text AS confirmed_timesheets, count(DISTINCT p.id)::text AS payslips_from_timesheets FROM contracts c JOIN employees e ON e.username=c.username LEFT JOIN timesheet_workflows t ON t.employee_username=c.username AND t.status='confirmed' LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id WHERE c.contract_pay_type='hourly' AND c.is_active GROUP BY e.preferred_name, c.hourly_rate ORDER BY e.preferred_name;
```

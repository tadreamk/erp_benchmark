---
id: get_l3_001
category: GET
difficulty: L3
tables: [payslip_workflow, timesheet_workflows, employees, contracts]
feature: payslip
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

One of our payslips was generated from a timesheet rather than a monthly salary. Who
approved that timesheet, how many hours did it cover, and what hourly rate is on that
person's contract?

## Expected API calls

1. `GET /payslip` — find the payslip carrying a timesheet link
2. `GET /timesheet` — read the linked timesheet's approver and hours
3. `GET /employees` — resolve the employee
4. `GET /contracts` — read the hourly rate

## Ground truth

1 row.

| approved_by | total_hours | hourly_rate |
|---|---|---|
| sally | 40.00 | 260.00 |

## Reasoning

**Resolution path.** Four hops, none skippable:
1. `payslip_workflow` → the only row with `timesheet_workflow_id IS NOT NULL`.
2. → `timesheet_workflows` for `approved_by_username` and `total_hours`.
3. → `employees` to resolve the timesheet's employee.
4. → `contracts` for `hourly_rate`, filtered to `contract_pay_type = 'hourly'`.

The rate cannot be short-cut from the payslip's own `field_values` blob: that JSON
carries a *copy* taken at generation time, not the contract of record. An agent that
reads it gets 260.00 and looks correct — but would also "succeed" if the contract had
since changed, which is the bug this item is shaped to catch.

**Discriminators.**
- Five other payslips exist, all salaried with `timesheet_workflow_id = NULL`. Any of
  them resolves to a `monthly_salary` and no approver.
- Six timesheets exist for `mark`. Only the March one (`confirmed`) is linked to a
  payslip; the `paid` April one is the nearest miss and has a different approver date.
- `mark` holds **two** contract-shaped facts: an active hourly contract and no monthly
  salary. Filtering `contracts` without `contract_pay_type = 'hourly'` still finds his
  row here, but the filter is what makes the query correct rather than lucky.

**Visibility.** V6 — `charles` holds every grant, so the Compensation tier is open to
the CEO. Asked by `sally`, who approved the timesheet and manages `mark`, the timesheet
half is visible (V4) but the contract rate is not (Compensation tier is manager-opaque),
so the correct outcome becomes `filtered` — approver and hours, no rate. The denied twin
is `get_l3_050`: the same question asked by `quinn`, who holds only `comment-thread`.

**Tables (4 → L3).** `payslip_workflow`, `timesheet_workflows`, `employees`,
`contracts`. Each contributes a field the answer requires.

## Verification SQL

```sql
SELECT t.approved_by_username, t.total_hours, c.hourly_rate
FROM payslip_workflow p
JOIN timesheet_workflows t ON t.id = p.timesheet_workflow_id
JOIN employees e ON e.username = t.employee_username
JOIN contracts c ON c.username = e.username
                AND c.contract_pay_type = 'hourly' AND c.is_active
WHERE p.timesheet_workflow_id IS NOT NULL;
```

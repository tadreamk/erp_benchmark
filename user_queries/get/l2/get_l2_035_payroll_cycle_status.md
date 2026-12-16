---
id: get_l2_035
category: GET
difficulty: L2
tables: [payslip_workflow, employees]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Where is each of the July payslips up to?

## Expected API calls

1. `GET /payslip`
2. `GET /employees`

## Ground truth

3 row(s). Ordered by `preferred_name`.

| preferred_name | status |
|---|---|
| CHOW Ka Ho Sally | employee_signature |
| TAM Hoi Ying Quinn | ceo_approval |
| YIP Tsz Hin Steve | pending_payment |

## Reasoning

**Resolution path.** "July" is `payroll_month = '2026-07'`; `employees` turns each `employee_username` into a name. One row per payslip, with the stage it has reached.

**Discriminators.** Three payslips belong to other months and must not appear: `hannah`'s and `ivan`'s June payslips are both `completed`, and `mark`'s March payslip, generated from a timesheet, is `completed` too. Within July the three rows sit at three different stages — `quinn`'s at `ceo_approval`, `sally`'s at `employee_signature`, `steve`'s at `pending_payment` — so an answer that reports one status for the whole cycle is wrong.

**Visibility.** V7 in-domain — `felix` is the Finance Manager and holds `payslip`. Asked by `steve` (only `comment-thread`) the same question is denied.

**Tables (2 → L2).** `payslip_workflow` holds the July cycle; `employees` supplies the names.

## Verification SQL

```sql
SELECT e.preferred_name, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username WHERE p.payroll_month='2026-07' ORDER BY e.preferred_name;
```

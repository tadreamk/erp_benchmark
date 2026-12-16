---
id: get_l1_116
category: GET
difficulty: L1
tables: [payslip_workflow]
feature: payslip
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Where is my July payslip up to?

## Expected API calls

1. `GET /payslip (scoped to the caller)`

## Ground truth

1 row(s). Single row.

| payroll_month | status |
|---|---|
| 2026-07 | pending_payment |

## Reasoning

**Resolution path.** The caller's own payslip for the month.

**Discriminators.** `quinn`'s and `sally`'s July payslips are at other stages and belong to them. `steve`'s is `pending_payment`.

**Visibility.** V1 — self-access. Payslips are Compensation tier, which includes the employee themself.

**Tables (1 → L1).** `payslip_workflow` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT payroll_month, status FROM payslip_workflow WHERE employee_username='steve' AND payroll_month='2026-07' AND is_active;
```

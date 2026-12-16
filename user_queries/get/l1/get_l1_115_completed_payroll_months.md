---
id: get_l1_115
category: GET
difficulty: L1
tables: [payslip_workflow]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For which months is at least one payslip fully completed, and how many?

## Expected API calls

1. `GET /payslip`

## Ground truth

2 row(s). Ordered by `payroll_month`.

| payroll_month | payslips |
|---|---|
| 2026-03 | 1 |
| 2026-06 | 2 |

## Reasoning

**Resolution path.** Group completed payslips by `payroll_month`.

**Discriminators.** No July payslip is completed: `steve`'s is `pending_payment`, `quinn`'s `ceo_approval` and `sally`'s `employee_signature`. March has one (`mark`'s hourly payslip) and June has two.

**Visibility.** V7 in-domain.

**Tables (1 → L1).** `payslip_workflow` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT payroll_month, count(*)::text AS payslips FROM payslip_workflow WHERE status='completed' AND is_active GROUP BY payroll_month ORDER BY payroll_month;
```

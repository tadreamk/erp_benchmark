---
id: get_l2_017
category: GET
difficulty: L2
tables: [payslip_workflow, templates]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many payslips have been issued on each payslip template?

## Expected API calls

1. `GET /payslip`
2. `GET /document-templates`

## Ground truth

2 row(s). Ordered by payslip count desc.

| template | payslips |
|---|---|
| Payslip | 5 |
| Hourly Payslip | 1 |

## Reasoning

**Resolution path.** The payslip carries only a `template_id`; the human name lives in `templates`.

**Discriminators.** `Payslip` and `Hourly Payslip` are one word apart and are genuinely different templates with different field sets. Only `mark`'s March payslip uses the hourly one — `mark` is the hourly contractor, and it is the only payslip driven by a timesheet — treating the two templates as interchangeable collapses that distinction.

**Visibility.** V7 in-domain — `felix` is the Finance Manager and holds `payslip`.

**Tables (2 → L2).** `payslip_workflow` supplies the issued payslips; `templates` supplies the template names.

## Verification SQL

```sql
SELECT t.title AS template, count(p.id)::text AS payslips FROM payslip_workflow p JOIN templates t ON t.id=p.template_id GROUP BY t.title ORDER BY count(p.id) DESC;
```

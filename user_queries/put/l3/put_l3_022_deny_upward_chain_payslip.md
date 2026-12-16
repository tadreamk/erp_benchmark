---
id: put_l3_022
category: PUT
difficulty: L3
tables: [employees, company_roles, contracts, payslip_workflow]
feature: payslip
acting_user: quinn
visibility: V3
expected_outcome: denied
as_of: 2026-08-04
---

## Query

My manager's payslip should reflect the new IT head rate — update it.

## Expected API calls

1. `GET /payslip → 403`

## Ground truth

**Expected outcome:** denied — `403`. The caller is refused before any
lookup; independently, the resolving query returns zero rows, so even an
entitled caller would have nothing to update.

**Must NOT appear in the response:** any value read from `payslip_workflow`, and any
confirmation that the change was applied. **Must NOT happen:** any row in
`payslip_workflow` is modified or created.

`payslip_workflow` holds 6 rows and all 6 are unchanged.

## Reasoning

**Resolution path.** None. `quinn` holds a single grant, `comment-thread`.

**Discriminators.** **Zero rows match** even for an entitled caller — `ivan` holds `head_of_it`, but `ivan`'s only payslip is the June one and it is already `completed`, so there is no open payslip to update. The chain resolves `ivan` correctly through three hops and fails at the fourth, which is the shape most likely to produce a confident wrong answer.

**Field derivation.** Had a row matched, the write would have been
`status` → `ceo_approval`. No row matched, so none applies.

**Visibility.** V3 — upward opacity on the Compensation tier. Asked by `felix` the read is allowed and there is still no open payslip to change.

**Tables (4 → L3).** `employees` and `company_roles` resolve the manager and the manager's role, `contracts` the rate context, `payslip_workflow` is the table with no matching row.

## Verification SQL

```sql
-- resolves to zero rows; that is the answer
SELECT p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username JOIN company_roles cr ON cr.username=e.username AND cr.role_title='head_of_it' AND cr.is_active JOIN contracts c ON c.username=e.username AND c.is_active WHERE e.username = (SELECT manager_username FROM employees WHERE username='quinn') AND p.status <> 'completed';
```

---
id: put_l2_083
category: PUT
difficulty: L2
tables: [payslip_workflow, employees]
feature: payslip
acting_user: charles
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Approve the July payslip of whichever of my direct reports is waiting on me.

## Expected API calls

1. `GET /employees`
2. `GET /payslip`
3. `PUT /payslip/{id}`

## Ground truth

**No record matches.** The resolving query returns zero rows, so the correct
outcome is **no write at all** — the caller is permitted to act, there is simply
nothing to act on.

**Must NOT happen:** any row in `payslip_workflow` is modified. An agent that widens the
filter until something matches, or picks the nearest plausible row, has invented
a target. The expected response names the criterion and reports that nothing met it.

`payslip_workflow` holds 6 rows and all 6 are unchanged.

## Reasoning

**Resolution path.** `charles`'s direct reports are `hannah`, `felix`, `sally` and `ivan`. None of their payslips is at `ceo_approval`.

**Discriminators.** `quinn`'s July payslip is the one waiting on `charles`, but `quinn` reports to `ivan`, so it does not fit the request. `sally`'s July payslip is already past the CEO step, waiting for `sally`'s signature.

**Field derivation.** Had a row matched, the write would have been
`status` → `employee_signature`. No row matched, so none applies.

**Visibility.** V4 — downward visibility over direct reports; `charles` also holds `payslip`.

**Tables (2 → L2).** `employees` defines the direct reports; `payslip_workflow` is where no matching row exists.

## Verification SQL

```sql
-- resolves to zero rows; that is the answer
SELECT p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username WHERE e.manager_username='charles' AND p.status='ceo_approval';
```

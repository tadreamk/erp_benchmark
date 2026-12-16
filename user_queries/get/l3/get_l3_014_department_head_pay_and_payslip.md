---
id: get_l3_014
category: GET
difficulty: L3
tables: [contracts, employees, company_roles, payslip_workflow]
feature: employee
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each leadership role, who holds it, what is their monthly salary, and what was the month of their last payslip?

## Expected API calls

1. `GET /company-roles`
2. `GET /employees`
3. `GET /contracts`
4. `GET /payslip`

## Ground truth

5 row(s). Ordered by `role_title`.

| role_title | preferred_name | monthly_salary | last_payslip |
|---|---|---|---|
| ceo | CHAN Kar Lok Charles | 120000.00 | — |
| head_of_finance | LEE Chun Kit Felix | 82000.00 | — |
| head_of_hr | WONG Sze Man Hannah | 78000.00 | 2026-06 |
| head_of_it | HO Chi Wai Ivan | 80000.00 | 2026-06 |
| head_of_recruitment | WONG Sze Man Hannah | 78000.00 | 2026-06 |

## Reasoning

**Resolution path.** "Department head" resolves through `company_roles` (one row per active role), then `employees` for the name, the active `contracts` row for the salary, and `payslip_workflow` for the latest payroll month. The payslip hop is a left join: a head with no payslip still appears.

**Discriminators.** `hannah` holds two roles, `head_of_hr` and `head_of_recruitment`, so `hannah` appears twice — collapsing by person loses a role. `charles` and `felix` have no payslip at all, so their `last_payslip` is empty rather than missing from the answer. `hannah`'s inactive HR Executive contract must not supply a second salary; only the active contract counts. `sally` heads Sales & Marketing but has no `company_roles` row, so `sally` is not in the result, and `mark`'s hourly contract and payslips are not a head's.

**Visibility.** V6 — `charles` holds every grant, including `contracts` and `payslip`, so both protected halves are readable. Asked by `ivan` (no `contracts` or `payslip` grant) this is denied; asked by `hannah` only the contracts half is reachable.

**Tables (4 → L3).** `company_roles` and `employees` identify the heads; `contracts` and `payslip_workflow` hold the pay figures.

## Verification SQL

```sql
SELECT cr.role_title, e.preferred_name, c.monthly_salary::text, max(p.payroll_month) AS last_payslip FROM company_roles cr JOIN employees e ON e.username=cr.username JOIN contracts c ON c.username=e.username AND c.is_active LEFT JOIN payslip_workflow p ON p.employee_username=e.username WHERE cr.is_active GROUP BY cr.role_title, e.preferred_name, c.monthly_salary ORDER BY cr.role_title;
```

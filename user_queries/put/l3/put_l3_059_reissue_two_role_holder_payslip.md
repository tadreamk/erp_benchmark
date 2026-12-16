---
id: put_l3_059
category: PUT
difficulty: L3
tables: [payslip_workflow, company_roles, employees, contracts]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The June payslip of the person who holds two company roles was re-issued — point the employee copy at https://storage.synthetic.invalid/payslip/2026-06-reissue-01.pdf.

## Expected API calls

1. `GET /company-roles`
2. `GET /payslip`
3. `PUT /payslip/{id}`

## Ground truth

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `onedrive_url_employee` | `https://storage.synthetic.invalid/payslip/hannah-2026-06.pdf` | **`https://storage.synthetic.invalid/payslip/2026-06-reissue-01.pdf`** |
| `employee_username` | `hannah` | unchanged |
| `payroll_month` | `2026-06` | unchanged |
| `status` | `completed` | unchanged |

**Side effects:** None.

`payslip_workflow` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** `hannah` holds `head_of_hr` and `head_of_recruitment`; `hannah`'s June payslip is `completed` with an employee copy already filed.

**Discriminators.** `ivan` also has a completed June payslip with one role. The admin copy is a separate field and stays as it is. The status stays `completed`.

**Field derivation.** `onedrive_url_employee` → `https://storage.synthetic.invalid/payslip/2026-06-reissue-01.pdf`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `payslip`.

**Tables (4 → L3).** `company_roles` finds the two-role holder, `employees` and `contracts` confirm the person, and `payslip_workflow` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.employee_username, p.payroll_month, p.onedrive_url_employee, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username JOIN contracts k ON k.username=e.username AND k.is_active WHERE p.payroll_month='2026-06' AND e.username IN (SELECT username FROM company_roles WHERE is_active GROUP BY username HAVING count(*)=2);
```

---
id: put_l2_077
category: PUT
difficulty: L2
tables: [payslip_workflow, contracts]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

File the employee copy of the part-timer's July payslip — it is at https://storage.synthetic.invalid/payslip/2026-07-pt-01.pdf.

## Expected API calls

1. `GET /contracts`
2. `GET /payslip`
3. `PUT /payslip/{id}`

## Ground truth

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `onedrive_url_employee` | `NULL` | **`https://storage.synthetic.invalid/payslip/2026-07-pt-01.pdf`** |
| `employee_username` | `quinn` | unchanged |
| `payroll_month` | `2026-07` | unchanged |
| `onedrive_url_admin` | `NULL` | unchanged |

**Side effects:** None.

`payslip_workflow` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** The only active part-time contract is `quinn`'s, and `quinn` has a July payslip with no copies filed.

**Discriminators.** The admin copy is a different field and stays empty. `steve`'s and `sally`'s July payslips are for full-time staff.

**Field derivation.** `onedrive_url_employee` → `https://storage.synthetic.invalid/payslip/2026-07-pt-01.pdf`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `payslip`.

**Tables (2 → L2).** `contracts` resolves the part-timer; `payslip_workflow` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.employee_username, p.payroll_month, coalesce(p.onedrive_url_employee,'NULL') AS onedrive_url_employee, coalesce(p.onedrive_url_admin,'NULL') AS onedrive_url_admin FROM payslip_workflow p JOIN contracts c ON c.username=p.employee_username AND c.is_active WHERE c.employment_type='Part-time' AND p.payroll_month='2026-07';
```

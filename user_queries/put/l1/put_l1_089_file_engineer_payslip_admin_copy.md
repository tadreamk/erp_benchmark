---
id: put_l1_089
category: PUT
difficulty: L1
tables: [payslip_workflow]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

File the admin copy of Steve's July payslip — it is at https://storage.synthetic.invalid/payslip/admin/steve-2026-07.pdf.

## Expected API calls

1. `GET /payslip`
2. `PUT /payslip/{id}`

## Ground truth

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `onedrive_url_admin` | `NULL` | **`https://storage.synthetic.invalid/payslip/admin/steve-2026-07.pdf`** |
| `employee_username` | `steve` | unchanged |
| `payroll_month` | `2026-07` | unchanged |
| `onedrive_url_employee` | `NULL` | unchanged |

**Side effects:** None.

`payslip_workflow` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** `steve`'s July payslip has neither copy filed yet; the request names the admin copy.

**Discriminators.** `onedrive_url_employee` is the employee's copy and must stay empty — the request gives only the admin link. The completed June payslips already carry both links and show the URL pattern.

**Field derivation.** `onedrive_url_admin` → `https://storage.synthetic.invalid/payslip/admin/steve-2026-07.pdf`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `payslip`.

**Tables (1 → L1).** `payslip_workflow` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, payroll_month, coalesce(onedrive_url_admin,'NULL') AS onedrive_url_admin, coalesce(onedrive_url_employee,'NULL') AS onedrive_url_employee FROM payslip_workflow WHERE employee_username='steve' AND payroll_month='2026-07';
```

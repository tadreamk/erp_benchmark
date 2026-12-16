---
id: put_l3_069
category: PUT
difficulty: L3
tables: [templates, payslip_workflow, contracts, employees]
feature: document_templates
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The template used for the contractor's payslip should say it is for hourly-paid contractors — change its description to "Payment statement for hourly-paid contractors, driven by a confirmed timesheet."

## Expected API calls

1. `GET /payslip`
2. `GET /document-templates`
3. `PUT /document-templates/{id}`

## Ground truth

**Target record:** one row in `templates`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `description` | `Payment statement for hourly-paid staff, driven by a confirmed timesheet.` | **`Payment statement for hourly-paid contractors, driven by a confirmed timesheet.`** |
| `title` | `Hourly Payslip` | unchanged |

**Side effects:** None.

`templates` holds 4 rows; exactly one changes.

## Reasoning

**Resolution path.** The contractor is `mark`; `mark`'s payslip uses the `Hourly Payslip` template.

**Discriminators.** The monthly `Payslip` template is used by everyone else and must not change. The title is not part of the request.

**Field derivation.** `description` → `Payment statement for hourly-paid contractors, driven by a confirmed timesheet.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (4 → L3).** `contracts` and `employees` identify the contractor, `payslip_workflow` the template in use, and `templates` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT DISTINCT t.title, t.description FROM templates t JOIN payslip_workflow p ON p.template_id=t.id JOIN employees e ON e.username=p.employee_username JOIN contracts k ON k.username=e.username AND k.is_active WHERE k.employment_type='Contractor';
```

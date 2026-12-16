---
id: put_l2_081
category: PUT
difficulty: L2
tables: [templates, payslip_workflow]
feature: document_templates
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The template behind the contractor's completed payslip should be called Hourly Payslip (Contractor).

## Expected API calls

1. `GET /payslip`
2. `GET /document-templates`
3. `PUT /document-templates/{id}`

## Ground truth

**Target record:** one row in `templates`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `title` | `Hourly Payslip` | **`Hourly Payslip (Contractor)`** |
| `category` | `finance` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None. Payslips keep their link to the template.

`templates` holds 4 rows; exactly one changes.

## Reasoning

**Resolution path.** `mark`'s March payslip uses the `Hourly Payslip` template.

**Discriminators.** Every other payslip uses the monthly `Payslip` template, which must keep its name. Only the title changes.

**Field derivation.** `title` → `Hourly Payslip (Contractor)`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (2 → L2).** `payslip_workflow` locates the template in use; `templates` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.title, t.category, t.is_active::text FROM templates t JOIN payslip_workflow p ON p.template_id=t.id WHERE p.employee_username='mark';
```

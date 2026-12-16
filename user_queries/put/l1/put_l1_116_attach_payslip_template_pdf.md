---
id: put_l1_116
category: PUT
difficulty: L1
tables: [templates]
feature: document_templates
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The new monthly payslip layout is ready — point the payslip template at https://storage.synthetic.invalid/templates/payslip-v2.pdf.

## Expected API calls

1. `GET /document-templates`
2. `PUT /document-templates/{id}`

## Ground truth

**Target record:** one row in `templates`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `pdf_url` | `NULL` | **`https://storage.synthetic.invalid/templates/payslip-v2.pdf`** |
| `title` | `Payslip` | unchanged |
| `category` | `finance` | unchanged |

**Side effects:** None.

`templates` holds 4 rows; exactly one changes.

## Reasoning

**Resolution path.** Two templates are payslips; "monthly" picks `Payslip`, not `Hourly Payslip`.

**Discriminators.** `Hourly Payslip` is the near-miss — same category, similar title, used for `mark`'s timesheet-driven pay. No template has a PDF yet, so there is no earlier version to overwrite.

**Field derivation.** `pdf_url` → `https://storage.synthetic.invalid/templates/payslip-v2.pdf`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, category, coalesce(pdf_url,'NULL') AS pdf_url FROM templates WHERE title='Payslip';
```

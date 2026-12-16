---
id: put_l1_031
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

We are not issuing the hourly payslip template any more — retire it.

## Expected API calls

1. `GET /document-templates`
2. `PUT /document-templates/{id}`

## Ground truth

**Target record:** one row in `templates`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `title` | `Hourly Payslip` | unchanged |
| `category` | `finance` | unchanged |

**Side effects:** None. Existing documents keep their template reference; only new selection is blocked.

`templates` holds 4 rows; exactly one changes.

## Reasoning

**Resolution path.** Exact title match; `is_active` gates whether a template can be selected for a new document.

**Discriminators.** The `Payslip` template is the near-miss — same category, one word apart, and used by five of the six payslips. Retiring it would break the monthly payroll run. The hourly template is referenced by exactly one payslip, which keeps its `template_id`.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, category, is_active::text FROM templates WHERE title='Hourly Payslip';
```

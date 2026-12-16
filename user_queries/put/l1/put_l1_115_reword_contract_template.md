---
id: put_l1_115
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

The employment contract template now covers part-time staff too — change its description to "Full-time and part-time contract covering probation, salary, leave, MPF and termination."

## Expected API calls

1. `GET /document-templates`
2. `PUT /document-templates/{id}`

## Ground truth

**Target record:** one row in `templates`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `description` | `Full-time contract covering probation, salary, leave, MPF and termination.` | **`Full-time and part-time contract covering probation, salary, leave, MPF and termination.`** |
| `title` | `Employment Contract` | unchanged |
| `category` | `contract` | unchanged |

**Side effects:** None.

`templates` holds 4 rows; exactly one changes.

## Reasoning

**Resolution path.** One template is in the `contract` category, `Employment Contract`.

**Discriminators.** The two payslip templates are `finance` and the handbook acknowledgement is `onboarding`. The title must not change, and the field list is not part of the request.

**Field derivation.** `description` → `Full-time and part-time contract covering probation, salary, leave, MPF and termination.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, category, description FROM templates WHERE category='contract';
```

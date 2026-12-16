---
id: put_l1_060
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

The handbook acknowledgement template should make clear it is signed in the new joiner's first week — change its description to "Staff handbook acknowledgement, signed in the new joiner's first week."

## Expected API calls

1. `GET /document-templates`
2. `PUT /document-templates/{id}`

## Ground truth

**Target record:** one row in `templates`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `description` | `Staff handbook acknowledgement signed during onboarding.` | **`Staff handbook acknowledgement, signed in the new joiner's first week.`** |
| `title` | `Handbook Acknowledgement` | unchanged |
| `category` | `onboarding` | unchanged |

**Side effects:** None. Documents already produced from the template are unaffected.

`templates` holds 4 rows; exactly one changes.

## Reasoning

**Resolution path.** Exact title match resolves one template in the `onboarding` category.

**Discriminators.** `Employment Contract` is the other new-joiner document and the near-miss for "signed in the first week". The template's `fields` and `pdf_url` must not change — editing the description does not re-issue the document, and `is_active` stays true.

**Field derivation.** `description` → `Staff handbook acknowledgement, signed in the new joiner's first week.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, category, description FROM templates WHERE title='Handbook Acknowledgement';
```

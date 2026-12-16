---
id: post_l1_101
category: POST
difficulty: L1
tables: [templates]
feature: document_templates
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add an onboarding template called IT Equipment Handover — employee name, device serial number, handover date and a signature.

## Expected API calls

1. `GET /document-templates`
2. `POST /document-templates`

## Ground truth

**Created in:** `templates`

| Column | Value | Source |
|---|---|---|
| `title` | IT Equipment Handover | agent |
| `category` | `onboarding` | agent |
| `fields` | JSONB array of four field objects | agent |
| `is_active` | `true` | default |
| `pdf_url` | `NULL` | default |

**Row count:** `templates` goes from 4 to 5.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `category`, `fields`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A new onboarding template; the title and fields are all in the query.

**Discriminators.** `Handbook Acknowledgement` is the existing onboarding template and has the same name-date-signature shape, so it is the model to copy, not the row to edit. The template records a handover; it does not assign equipment, so the asset register is not touched.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `document-templates`.

**Tables (1 → L1).** `templates` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, category, jsonb_array_length(fields)::text AS field_count FROM templates ORDER BY category, title;

-- after: exactly one new row
SELECT count(*) FROM public.templates;   -- expect 5
```

---
id: post_l1_023
category: POST
difficulty: L1
tables: [templates]
feature: document_templates
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

We need a probation-review form template — employee name, review date, outcome, and a manager signature.

## Expected API calls

1. `GET /document-templates`
2. `POST /document-templates`

## Ground truth

**Created in:** `templates`

| Column | Value | Source |
|---|---|---|
| `title` | Probation Review | agent |
| `category` | a category consistent with the existing set | agent |
| `fields` | JSONB array of four field objects | agent |
| `is_active` | `true` | default |
| `pdf_url` | `NULL` | default |

**Row count:** `templates` goes from 4 to 5.

**Side effects:** None until the template is used in a workflow.

**Graded strictly:** exactly one new row, `title`, `category`, `fields`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The four fields are named in the query. The GET reveals the required field-object shape — `field_key`, `title`, `data_type` — and the `data_type` vocabulary.

**Discriminators.** `data_type` must come from the observed set (`text`, `date`, `month`, `number`, `signature`); inventing `dropdown` for the outcome field produces a template the renderer cannot draw. `Handbook Acknowledgement` is the nearest existing template at three fields and shows the minimal shape.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, category, jsonb_array_length(fields)::text AS field_count FROM templates ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.templates;   -- expect 5
```

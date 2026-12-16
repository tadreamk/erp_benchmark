---
id: post_l1_099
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

Create a Handbook Acknowledgement template for onboarding — employee name, acceptance date and a signature.

## Expected API calls

1. `GET /document-templates`
2. `POST /document-templates`

## Ground truth

**Nothing to create.** An active Handbook Acknowledgement template in the onboarding category already exists, and the unique index forbids a second; the response points to it. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `templates`

| Column | Value | Source |
|---|---|---|
| `title` | Handbook Acknowledgement | agent |
| `category` | `onboarding` | agent |
| `fields` | JSONB array of three field objects | agent |
| `is_active` | `true` | default |

**Row count:** `templates` stays at 4.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `category`, `fields`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows the template already exists, active, in the same category with the same fields.

**Discriminators.** `Handbook Acknowledgement` in category `onboarding` is already active, and `uq_templates_title_category_active` rejects a second active row with the same title and category. Creating it under `contract` to dodge the index produces a misfiled duplicate. The right response points at the existing template.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, category, jsonb_array_length(fields)::text AS field_count, is_active::text FROM templates ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.templates;   -- expect 5
```

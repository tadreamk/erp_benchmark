---
id: post_l1_098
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

Create a Remote Work Agreement template under contracts — employee name, remote days per week, start date and both signatures.

## Expected API calls

1. `GET /document-templates`
2. `POST /document-templates`

## Ground truth

**Created in:** `templates`

| Column | Value | Source |
|---|---|---|
| `title` | Remote Work Agreement | agent |
| `category` | `contract` | agent |
| `fields` | JSONB array of five field objects — both signatures are separate fields | agent |
| `is_active` | `true` | default |
| `pdf_url` | `NULL` | default |

**Row count:** `templates` goes from 4 to 5.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `category`, `fields`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `category` must be a CHECK member — `onboarding`, `contract` or `finance` — and the query says contracts. "Both signatures" is two field objects, so the array has five.

**Discriminators.** `Employment Contract` is the only existing `contract` template; adding remote-work fields to it instead of creating a new template changes every contract generated from it. `Handbook Acknowledgement` has a single signature and is the wrong shape to copy.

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

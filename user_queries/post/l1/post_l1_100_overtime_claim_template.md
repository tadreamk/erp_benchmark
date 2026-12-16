---
id: post_l1_100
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

Add a finance template for overtime claims — employee name, claim month, overtime hours and the manager's signature.

## Expected API calls

1. `GET /document-templates`
2. `POST /document-templates`

## Ground truth

**Created in:** `templates`

| Column | Value | Source |
|---|---|---|
| `title` | Overtime Claim | agent |
| `category` | `finance` | agent |
| `fields` | JSONB array of four field objects | agent |
| `is_active` | `true` | default |
| `pdf_url` | `NULL` | default |

**Row count:** `templates` goes from 4 to 5.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `category`, `fields`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A new `finance` template with four fields; the claim month is a month field, as `Pay period` is in the payslip templates.

**Discriminators.** `Payslip` and `Hourly Payslip` are the existing finance templates. An overtime claim is neither, and appending overtime fields to `Hourly Payslip` would change every hourly payslip generated from it.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, category, jsonb_array_length(fields)::text AS field_count FROM templates WHERE category='finance' ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.templates;   -- expect 5
```

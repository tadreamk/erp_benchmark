---
id: post_l1_108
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

Add a contract template for a Fixed-term Contractor Agreement — contractor name, hourly rate, term start and end dates, and both signatures.

## Expected API calls

1. `GET /document-templates`
2. `POST /document-templates`

## Ground truth

**Created in:** `templates`

| Column | Value | Source |
|---|---|---|
| `title` | Fixed-term Contractor Agreement | agent |
| `category` | `contract` | agent |
| `fields` | JSONB array of six field objects | agent |
| `is_active` | `true` | default |
| `pdf_url` | `NULL` | default |

**Row count:** `templates` goes from 4 to 5.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `category`, `fields`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Six fields: name, rate, two dates and two signatures.

**Discriminators.** `Employment Contract` is the salaried contract template and has no hourly-rate field. `Hourly Payslip` does carry an hourly rate, but it is a `finance` template — the wrong family. Creating the template does not change any row in `contracts`.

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

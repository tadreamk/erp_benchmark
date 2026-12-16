---
id: post_l2_027
category: POST
difficulty: L2
tables: [expenses, funding_sources]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

File the 40,000 conference sponsorship, split evenly between the ITF grant and the Harbour partnership.

## Expected API calls

1. `GET /funding-sources`
2. `GET /expense-management/categories`
3. `POST /expense-management/expenses`

## Ground truth

**Created in:** `expenses`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming the conference sponsorship | agent |
| `total_value` | `40000.00` | agent |
| `funding_allocation` | two elements of 20000.00, one per source id | agent |
| `expense_category_id` | a live category id | agent |
| `status` | `pending` | default |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `expenses` goes from 6 to 7.

**Side effects:** None until approval.

**Graded strictly:** exactly one new row, `title`, `total_value`, `funding_allocation`, `expense_category_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Both source ids must be resolved and embedded in a JSONB array whose amounts sum to `total_value`.

**Discriminators.** The array shape is `[{"amount": "...", "funding_source_id": "..."}]` — a single element carrying the full 40,000 against one source is the common error, and it reconciles against `total_value` so nothing looks wrong. The `Internal R&D Allocation` is `pending`, not `active`, and must not be one of the two; `Series A Investment Tranche` is active but not named.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `expense-management` and `funding-sources`.

**Tables (2 → L2).** `funding_sources` supplies the two source ids; `expenses` is the write target carrying the allocation array.

## Verification SQL

```sql
-- context the agent must read first
SELECT f.id::text, f.source_name, f.funding_type, f.status FROM funding_sources f WHERE f.status='active' ORDER BY f.source_name;

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 7
```

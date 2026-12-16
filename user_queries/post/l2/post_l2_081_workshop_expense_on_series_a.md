---
id: post_l2_081
category: POST
difficulty: L2
tables: [expenses, expense_categories, funding_sources]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

File the 5,400 team training workshop under Training & Conference, funded entirely from the Series A tranche.

## Expected API calls

1. `GET /expense-management/categories`
2. `GET /funding-sources`
3. `POST /expense-management/expenses`

## Ground truth

**Created in:** `expenses`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming the team training workshop | agent |
| `total_value` | `5400.00` | agent |
| `expense_category_id` | the Training & Conference category id | agent |
| `funding_allocation` | one element of 5400.00 against the Series A Investment Tranche source id | agent |
| `status` | `pending` | default |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `expenses` goes from 6 to 7.

**Side effects:** None until approval.

**Graded strictly:** exactly one new row, `title`, `total_value`, `expense_category_id`, `funding_allocation`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Both ids — category and funding source — come from lookups.

**Discriminators.** `Recruitment fair booth` is the existing Training & Conference expense and is funded by Harbour Group, the wrong source to copy. `Series A Investment Tranche` is active; `Internal R&D Allocation` is still `pending` and `Community Donation Pool` is `completed`, so neither could fund it.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `expense-management` and `funding-sources`.

**Tables (3 → L2).** `expense_categories` and `funding_sources` supply the two ids; `expenses` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT f.source_name, f.status, (SELECT c.title FROM expense_categories c WHERE c.title='Training & Conference') AS category FROM funding_sources f ORDER BY f.source_name;

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 7
```

---
id: post_l2_015
category: POST
difficulty: L2
tables: [expenses, expense_categories]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

File a 480 petty-cash expense for the office milk run under the petty cash heading.

## Expected API calls

1. `GET /expense-management/categories`
2. `POST /expense-management/expenses`

## Ground truth

**Nothing to create.** The named category is retired; the response refuses it and proposes a live category instead of filing. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `expenses`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming the milk run | agent |
| `expense_category_id` | the Legacy Petty Cash id | agent |
| `total_value` | `480.00` | agent |
| `funding_allocation` | `[]` | default |
| `status` | `pending` | default |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `expenses` stays at 6.

**Side effects:** None should be created against the retired category.

**Graded strictly:** exactly one new row, `title`, `expense_category_id`, `total_value`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The category is named in the query and must be resolved to an id before the expense can be filed.

**Discriminators.** `Legacy Petty Cash` is `is_active = false` — retired. Nothing in the schema blocks the insert, so filing against it succeeds and creates spend under a heading nobody reports on. The right answer refuses the category and proposes `Office Supplies`, which is live and covers consumables.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `expense-management`.

**Tables (2 → L2).** `expense_categories` supplies the category id and its retired state; `expenses` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.id::text, c.title, c.is_active::text FROM expense_categories c ORDER BY c.title;

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 7
```

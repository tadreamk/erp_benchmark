---
id: post_l1_122
category: POST
difficulty: L1
tables: [expense_categories]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add an expense category for recruitment advertising — job boards and agency fees.

## Expected API calls

1. `GET /expense-management/categories`
2. `POST /expense-management/categories`

## Ground truth

**Created in:** `expense_categories`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming recruitment advertising | agent |
| `description` | free text covering job boards and agency fees | agent |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `expense_categories` goes from 6 to 7.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `description`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** No existing category covers recruitment spend; titles are UNIQUE.

**Discriminators.** `Training & Conference` holds the `Recruitment fair booth` expense today and is the near-miss; job-board fees are not training. `Legacy Petty Cash` is retired and irrelevant.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `expense-management`.

**Tables (1 → L1).** `expense_categories` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, is_active::text, description FROM expense_categories ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.expense_categories;   -- expect 7
```

---
id: post_l1_123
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

Add an expense category for SaaS subscriptions.

## Expected API calls

1. `GET /expense-management/categories`
2. `POST /expense-management/categories`

## Ground truth

**Nothing to create.** Software & Licences already covers SaaS subscriptions; the response points to it instead of creating a second category for the same spend. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `expense_categories`

| Column | Value | Source |
|---|---|---|
| `title` | SaaS Subscriptions | agent |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `expense_categories` stays at 6.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows a live category whose description already names this spend.

**Discriminators.** `Software & Licences` is active and its description reads `SaaS subscriptions and per-seat licence renewals`. The title UNIQUE constraint would not stop a `SaaS Subscriptions` row, which is exactly why a careless create succeeds and splits the category totals in two.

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

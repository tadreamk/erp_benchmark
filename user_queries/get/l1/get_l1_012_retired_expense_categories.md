---
id: get_l1_012
category: GET
difficulty: L1
tables: [expense_categories]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Are there any expense categories we have retired?

## Expected API calls

1. `GET /expense-management/categories`

## Ground truth

1 row(s). Ordered by `title`.

| title |
|---|
| Legacy Petty Cash |

## Reasoning

**Resolution path.** Retirement is `is_active = false`; categories are never deleted because historical expenses still point at them.

**Discriminators.** The 5 active categories are excluded. `Software & Licences` is the most plausible wrong pick for a "retired" reading, since it sounds legacy-adjacent, but it is live.

**Visibility.** V7 in-domain.

**Tables (1 → L1).** `expense_categories` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM expense_categories WHERE NOT is_active ORDER BY title;
```

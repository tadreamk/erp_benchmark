---
id: get_l2_079
category: GET
difficulty: L2
tables: [expenses, expense_categories]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Has anything been filed under an expense category we have since retired?

## Expected API calls

1. `GET /expense-management/categories`
2. `GET /expense-management/expenses`

## Ground truth

0 row(s). No rows expected.

_0 rows._

## Reasoning

**Resolution path.** Join each expense to its category and keep retired categories.

**Discriminators.** `Legacy Petty Cash` is the only retired category and no expense uses it, so the answer is **empty**. The deactivated `Duplicate taxi claim` is a retired *expense*, not one in a retired *category* — it sits under `Travel & Transport`, which is live.

**Visibility.** V7 in-domain.

**Tables (2 → L2).** `expenses` gives each expense's category id; `expense_categories` says whether it is retired.

## Verification SQL

```sql
SELECT x.title, c.title AS category FROM expenses x JOIN expense_categories c ON c.id=x.expense_category_id WHERE NOT c.is_active;
```

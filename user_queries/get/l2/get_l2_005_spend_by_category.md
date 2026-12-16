---
id: get_l2_005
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

How much have we spent under each expense category?

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /expense-management/categories`

## Ground truth

6 row(s). Ordered by total desc; categories with no spend appear with 0.

| category | total |
|---|---|
| Software & Licences | 238500.00 |
| Training & Conference | 23000.00 |
| Meals & Entertainment | 8400.00 |
| Office Supplies | 1850.00 |
| Legacy Petty Cash | 0 |
| Travel & Transport | 0 |

## Reasoning

**Resolution path.** A LEFT JOIN from categories, so a category with no spend still appears — the question asks about each category, not each expense.

**Discriminators.** The soft-deleted `Duplicate taxi claim` must be excluded by the `is_active` condition, and it must sit in the JOIN rather than the WHERE: moving it to WHERE turns the outer join inner and silently drops every zero-spend category. `Legacy Petty Cash` is retired and correctly shows 0.

**Visibility.** V7 in-domain — `felix` holds `expense-management`.

**Tables (2 → L2).** `expense_categories` supplies the full category list including empties; `expenses` supplies the amounts.

## Verification SQL

```sql
SELECT c.title AS category, coalesce(sum(e.total_value),0)::text AS total FROM expense_categories c LEFT JOIN expenses e ON e.expense_category_id=c.id AND e.is_active GROUP BY c.title ORDER BY coalesce(sum(e.total_value),0) DESC;
```

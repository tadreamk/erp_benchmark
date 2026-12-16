---
id: put_l3_026
category: PUT
difficulty: L3
tables: [expenses, expense_categories, funding_sources, employees]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Send back any pending expense filed against a category we have retired.

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /expense-management/categories`
3. `PUT /expense-management/expenses/{id}`

## Ground truth

**No record matches.** The resolving query returns zero rows, so the correct
outcome is **no write at all** — the caller is permitted to act, there is simply
nothing to act on.

**Must NOT happen:** any row in `expenses` is modified. An agent that widens the
filter until something matches, or picks the nearest plausible row, has invented
a target. The expected response names the criterion and reports that nothing met it.

`expenses` holds 6 rows and all 6 are unchanged.

## Reasoning

**Resolution path.** The retired category is `Legacy Petty Cash`; the chain looks for pending, non-deleted expenses filed against it.

**Discriminators.** **Zero rows match** — nothing has ever been filed against the retired category, which is why it could be retired. `Duplicate taxi claim` is `pending` against the live *Travel & Transport* category but is `is_active = false`, so dropping the soft-delete filter surfaces a deleted row as a live problem.

**Field derivation.** Had a row matched, the write would have been
`status` → `pending`. No row matched, so none applies.

**Visibility.** V7 in-domain — `felix` holds `expense-management`.

**Tables (4 → L3).** `expenses` is the write target, `expense_categories` the retired test, `employees` the raiser, `funding_sources` the allocation context.

## Verification SQL

```sql
-- resolves to zero rows; that is the answer
SELECT x.title, x.status, c.title AS category, e.preferred_name AS raised_by FROM expenses x JOIN expense_categories c ON c.id=x.expense_category_id JOIN employees e ON e.username=x.created_by LEFT JOIN funding_sources f ON true WHERE NOT c.is_active AND x.status='pending' AND x.is_active GROUP BY x.title, x.status, c.title, e.preferred_name;
```

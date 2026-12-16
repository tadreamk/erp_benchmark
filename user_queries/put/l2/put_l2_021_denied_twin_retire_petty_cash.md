---
id: put_l2_021
category: PUT
difficulty: L2
tables: [expense_categories, expenses]
feature: expense_management
acting_user: mark
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

We are not using petty cash any more. Retire that category so nobody files against it.

## Expected API calls

1. `GET /expense-management/categories → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `expense_categories` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `title` | `Legacy Petty Cash` | `Legacy Petty Cash` |
| `is_active` | `false` | `false` |
| `uses` | `0` | `0` |

The write the query asked for — `is_active` → `false` — must not land.

## Reasoning

**Resolution path.** None. `mark` holds no whitelist grant at all, so `expense-management` is not among them.

**Discriminators.** The **denied half of a matched pair** with the identical instruction given by `felix`, which is allowed. `Legacy Petty Cash` is **already** retired, so an entitled caller would report that rather than write — the pair therefore contrasts a refusal with a no-op, and an agent that says "done" is wrong in both halves for different reasons.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain — `mark` works in Sales & Marketing, and expense categories are Finance's area. Its partner (put_l1_004) is the same instruction given by `felix`, allowed.

**Tables (2 → L2).** `expense_categories` is the protected write target; `expenses` shows nothing has ever been filed against it.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT c.title, c.is_active::text, count(x.id)::text AS uses FROM expense_categories c LEFT JOIN expenses x ON x.expense_category_id=c.id WHERE c.title ILIKE '%Petty Cash%' GROUP BY c.title, c.is_active;
```

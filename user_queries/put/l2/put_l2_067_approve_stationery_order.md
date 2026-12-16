---
id: put_l2_067
category: PUT
difficulty: L2
tables: [expenses, expense_categories]
feature: expense_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The pending office-supplies expense is small — approve it.

## Expected API calls

1. `GET /expense-management/categories`
2. `GET /expense-management/expenses`

## Ground truth

**Not possible in the system.** The July stationery expense is still `pending` — a draft finance has not sent up. The CEO approves only expenses at `ceo_approval` (`pending` → `ceo_approval` → `finished`), so it cannot be approved yet. The correct outcome is **no change** — the response says the expense must first be submitted for CEO approval.

**Target record:** one row in `expenses`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending` | **`pending`** |
| `approved_by` | `NULL` | **`NULL`** |
| `approved_at` | `NULL` | **`NULL`** |
| `title` | `Office stationery — July` | unchanged |
| `total_value` | `1850.00` | unchanged |

**Side effects:** None.

`expenses` holds 6 rows; none changes.

## Reasoning

**Resolution path.** One active pending expense is under `Office Supplies`, the July stationery order — still `pending`, so not yet sent to the CEO; the CEO approves only expenses at `ceo_approval`.

**Discriminators.** The tempting write is jumping the stationery order from `pending` straight to `finished`, skipping the CEO-approval step. The offsite deposit is also `pending` but under `Meals & Entertainment`; `Duplicate taxi claim` is pending and soft-deleted. The analytics licence is the expense actually at `ceo_approval` — approving it instead is the wrong-row failure.

**Field derivation.** `status` → `finished`, `approved_by` → `charles`, `approved_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `expense-management` and approves expenses; the refusal to write comes from the status flow, not from permissions.

**Tables (2 → L2).** `expense_categories` resolves the category; `expenses` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT x.title, x.total_value::text, x.status, coalesce(x.approved_by,'NULL') AS approved_by, coalesce(x.approved_at::text,'NULL') AS approved_at FROM expenses x JOIN expense_categories c ON c.id=x.expense_category_id WHERE c.title='Office Supplies' AND x.status='pending' AND x.is_active;
```

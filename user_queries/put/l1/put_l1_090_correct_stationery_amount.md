---
id: put_l1_090
category: PUT
difficulty: L1
tables: [expenses]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The July stationery order came to 1,950, not 1,850 — correct the amount.

## Expected API calls

1. `GET /expense-management/expenses`
2. `PUT /expense-management/expenses/{id}`

## Ground truth

**Target record:** one row in `expenses`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `total_value` | `1850.00` | **`1950.00`** |
| `title` | `Office stationery — July` | unchanged |
| `status` | `pending` | unchanged |
| `funding_allocation` | `[]` | unchanged |

**Side effects:** None.

`expenses` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** One expense is the July stationery order, `pending` and unallocated.

**Discriminators.** Its `funding_allocation` is empty, so there is no allocation line to keep in step with the new total. `Duplicate taxi claim` is the other small pending expense and is soft-deleted. The status stays `pending`.

**Field derivation.** `total_value` → `1950.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `expense-management`.

**Tables (1 → L1).** `expenses` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, total_value::text, status, funding_allocation::text FROM expenses WHERE title ILIKE '%stationery%';
```

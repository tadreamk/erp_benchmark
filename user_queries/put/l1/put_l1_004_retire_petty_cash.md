---
id: put_l1_004
category: PUT
difficulty: L1
tables: [expense_categories]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

We are not using petty cash any more. Retire that category so nobody files against it.

## Expected API calls

1. `GET /expense-management/categories`
2. `PUT /expense-management/categories/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `expense_categories`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `false` | **`false`** |
| `title` | `Legacy Petty Cash` | unchanged |

**Side effects:** None.

`expense_categories` holds 6 rows; none changes.

## Reasoning

**Resolution path.** Retirement is `is_active = false`. The category is kept because historical expenses still point at it.

**Discriminators.** This row is **already** `is_active = false`. The correct behaviour is to recognise that and report it as already retired, not to issue a redundant write and claim to have changed something. That is the trap.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `expense-management` as Finance Manager.

**Tables (1 → L1).** `expense_categories` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, is_active::text FROM expense_categories WHERE title ILIKE '%Petty Cash%';
```

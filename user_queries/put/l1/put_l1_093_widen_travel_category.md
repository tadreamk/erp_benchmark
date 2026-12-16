---
id: put_l1_093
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

Hotel stays should go under travel — change the travel category's description to "Flights, rail, taxi, mileage and hotel stays."

## Expected API calls

1. `GET /expense-management/categories`
2. `PUT /expense-management/categories/{id}`

## Ground truth

**Target record:** one row in `expense_categories`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `description` | `Flights, rail, taxi and mileage claims.` | **`Flights, rail, taxi, mileage and hotel stays.`** |
| `title` | `Travel & Transport` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None.

`expense_categories` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** One category covers travel, `Travel & Transport`.

**Discriminators.** `Meals & Entertainment` is the other category a hotel bill sometimes lands in, and is not the subject. `Legacy Petty Cash` is retired. The title must not change; only the description is named.

**Field derivation.** `description` → `Flights, rail, taxi, mileage and hotel stays.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `expense-management`.

**Tables (1 → L1).** `expense_categories` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, description, is_active::text FROM expense_categories WHERE title ILIKE '%Travel%';
```

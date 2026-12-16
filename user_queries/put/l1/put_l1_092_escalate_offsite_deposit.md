---
id: put_l1_092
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

Send the offsite venue deposit up to Charles for approval.

## Expected API calls

1. `GET /expense-management/expenses`
2. `PUT /expense-management/expenses/{id}`

## Ground truth

**Target record:** one row in `expenses`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending` | **`ceo_approval`** |
| `title` | `Team offsite venue deposit` | unchanged |
| `total_value` | `8400.00` | unchanged |
| `approved_by` | `NULL` | unchanged |

**Side effects:** None.

`expenses` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** The offsite deposit is `pending`; sending it to the CEO is the `ceo_approval` status.

**Discriminators.** The analytics licence is the only expense already at `ceo_approval`. Setting `finished` would approve it on `charles`'s behalf. `approved_by` stays empty until `charles` decides.

**Field derivation.** `status` → `ceo_approval`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `expense-management`.

**Tables (1 → L1).** `expenses` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, total_value::text, status, coalesce(approved_by,'NULL') AS approved_by FROM expenses WHERE title ILIKE '%offsite%';
```

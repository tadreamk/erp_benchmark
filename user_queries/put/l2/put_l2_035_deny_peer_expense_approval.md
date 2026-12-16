---
id: put_l2_035
category: PUT
difficulty: L2
tables: [expenses, employees]
feature: expense_management
acting_user: sally
visibility: V2
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Approve the offsite deposit — Hannah has been chasing it for a fortnight.

## Expected API calls

1. `GET /expense-management/expenses → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `expenses` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `title` | `Team offsite venue deposit` | `Team offsite venue deposit` |
| `status` | `pending` | `pending` |
| `created_by` | `hannah` | `hannah` |
| `total_value` | `8400.00` | `8400.00` |

The write the query asked for — `status` → `finished`, `approved_by` → `sally` — must not land.

## Reasoning

**Resolution path.** None. `sally` holds `customer-management` and `comment-thread`; `expense-management` is not among them, so even the read is refused.

**Discriminators.** `hannah` created the deposit and equally cannot approve it. `Office stationery — July` is `sally`'s own `pending` expense — the one expense row the caller has any claim to, and not the one asked about. `felix`, the Finance Manager, holds `expense-management` and is the nearest person who could act; approval at `ceo_approval` sits with `charles`.

**Field derivation.** `status` → `finished`, `approved_by` → `sally`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V2 — peer opacity: `hannah` and `sally` are peers, both reporting to `charles`. Asked by `charles` this is allowed.

**Tables (2 → L2).** `expenses` is the target the caller may read but not write; `employees` resolves the creator named in the query.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT x.title, x.status, x.created_by, x.total_value::text FROM expenses x JOIN employees e ON e.username=x.created_by WHERE x.title ILIKE '%offsite%';
```

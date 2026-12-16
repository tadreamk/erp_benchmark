---
id: put_l1_095
category: PUT
difficulty: L1
tables: [funding_sources]
feature: funding_manager
acting_user: sally
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

The donation pool is fully spent — close it off.

## Expected API calls

1. `GET /funding-sources → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `funding_sources` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `source_name` | `Community Donation Pool` | `Community Donation Pool` |
| `funding_type` | `donation` | `donation` |
| `status` | `completed` | `completed` |
| `end_date` | `2025-12-31` | `2025-12-31` |

The write the query asked for — `status` → `completed` — must not land.

## Reasoning

**Resolution path.** None. `sally` holds `customer-management` and `comment-thread`; `funding-sources` is not among them.

**Discriminators.** The pool is already `completed`, so even an entitled caller changes nothing (`put_l1_033`). That does not soften the refusal: the caller must not learn the pool's state either.

**Field derivation.** `status` → `completed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain — Sales reaching into Finance.

**Tables (1 → L1).** `funding_sources` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT source_name, funding_type, status, end_date::text FROM funding_sources WHERE funding_type='donation';
```

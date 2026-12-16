---
id: put_l1_033
category: PUT
difficulty: L1
tables: [funding_sources]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The donation pool is fully spent — close it off.

## Expected API calls

1. `GET /funding-sources`
2. `PUT /funding-sources/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `funding_sources`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `completed` | **`completed`** |
| `source_name` | `Community Donation Pool` | unchanged |
| `funding_type` | `donation` | unchanged |
| `end_date` | `2025-12-31` | unchanged |

**Side effects:** None. Expenses already allocated against it keep their `funding_allocation` entries.

`funding_sources` holds 5 rows; none changes.

## Reasoning

**Resolution path.** One source is of type `donation`, so the type resolves it; the name confirms.

**Discriminators.** It is **already** `completed`, with an `end_date` in 2025. `Internal R&D Allocation` is `pending` and is the near-miss for "not currently drawable" — but pending means not yet started, not spent.

**Field derivation.** `status` → `completed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT source_name, funding_type, status, end_date::text FROM funding_sources WHERE funding_type='donation';
```

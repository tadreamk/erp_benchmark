---
id: put_l1_094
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

The board has approved the internal R&D money — make that funding source active.

## Expected API calls

1. `GET /funding-sources`
2. `PUT /funding-sources/{id}`

## Ground truth

**Target record:** one row in `funding_sources`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending` | **`active`** |
| `source_name` | `Internal R&D Allocation` | unchanged |
| `funding_type` | `internal` | unchanged |
| `total_approved` | `500000.00` | unchanged |

**Side effects:** None. The team offsite deposit already charged to this source keeps its allocation.

`funding_sources` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** One source is `internal`, the Internal R&D Allocation, still `pending`.

**Discriminators.** It is the only `pending` source. `Community Donation Pool` is `completed` and must not be reopened. The amount stays at 500,000; the request is about status, not size.

**Field derivation.** `status` → `active`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT source_name, funding_type, status, total_approved::text FROM funding_sources WHERE funding_type='internal';
```

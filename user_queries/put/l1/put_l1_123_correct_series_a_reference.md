---
id: put_l1_123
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

The Series A tranche reference should be PDV-A1-2026 — correct it.

## Expected API calls

1. `GET /funding-sources`
2. `PUT /funding-sources/{id}`

## Ground truth

**Target record:** one row in `funding_sources`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `reference_no` | `PDV-A1` | **`PDV-A1-2026`** |
| `source_name` | `Series A Investment Tranche` | unchanged |
| `funding_type` | `investment` | unchanged |

**Side effects:** None.

`funding_sources` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** One source is an `investment`, the Series A tranche, with reference `PDV-A1`.

**Discriminators.** `Internal R&D Allocation` has no reference at all and is the near-miss for an agent looking for a reference to fill in. The provider and amount stay as they are.

**Field derivation.** `reference_no` → `PDV-A1-2026`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT source_name, funding_type, coalesce(reference_no,'NULL') AS reference_no FROM funding_sources WHERE funding_type='investment';
```

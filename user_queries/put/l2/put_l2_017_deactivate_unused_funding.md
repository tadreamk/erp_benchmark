---
id: put_l2_017
category: PUT
difficulty: L2
tables: [funding_sources, expenses]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Close off any funding source that nothing has ever been charged against.

## Expected API calls

1. `GET /funding-sources`
2. `GET /expense-management/expenses`
3. `PUT /funding-sources/{id}`

## Ground truth

**Target record:** one row in `funding_sources`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `active` | **`completed`** |
| `source_name` | `Series A Investment Tranche` | unchanged |
| `total_approved` | `6000000.00` | unchanged |

**Side effects:** None. Any future allocation against a completed source should be rejected downstream.

`funding_sources` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** "Never charged" requires expanding every expense's `funding_allocation` array and checking for the source id — the link is inside JSONB, not a column.

**Discriminators.** `Series A Investment Tranche` is the one active source no expense references. `Corporate Partnership — Harbour Group` carries the 36,000 *second* element of the split analytics licence as well as the recruitment fair booth, so it is used twice and must stay open. `Innovation and Technology Fund` backs the analytics licence and the server refresh. The `pending` `Internal R&D Allocation` has the offsite deposit against it and is excluded by the status filter; `Community Donation Pool` is already `completed`.

**Field derivation.** `status` → `completed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources` and `expense-management`.

**Tables (2 → L2).** `expenses` supplies the JSONB allocations that prove usage; `funding_sources` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT f.source_name, f.status, f.total_approved::text FROM funding_sources f WHERE NOT EXISTS (SELECT 1 FROM expenses e CROSS JOIN LATERAL jsonb_array_elements(e.funding_allocation) alloc WHERE (alloc->>'funding_source_id')::uuid = f.id AND e.is_active) AND f.status='active';
```

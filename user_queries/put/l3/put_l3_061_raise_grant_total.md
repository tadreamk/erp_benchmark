---
id: put_l3_061
category: PUT
difficulty: L3
tables: [funding_sources, expenses, expense_categories, employees]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The government grant that paid for the server refresh has been topped up to 2,600,000 — update the approved total.

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /funding-sources`
3. `PUT /funding-sources/{id}`

## Ground truth

**Target record:** one row in `funding_sources`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `total_approved` | `2400000.00` | **`2600000.00`** |
| `source_name` | `Innovation and Technology Fund` | unchanged |
| `funding_type` | `government` | unchanged |

**Side effects:** None.

`funding_sources` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** The server refresh is charged in full to the `Innovation and Technology Fund`, the only `government` source.

**Discriminators.** `Annual analytics platform licence` also draws on the grant, so it reaches the same source — that is fine, but an agent that picks `Corporate Partnership — Harbour Group` from that split has the wrong pool. Only the approved total changes; the dates and status stay.

**Field derivation.** `total_approved` → `2600000.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (4 → L3).** `expenses`, `expense_categories` and `employees` locate the server refresh, and `funding_sources` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT f.source_name, f.funding_type, f.total_approved::text FROM funding_sources f JOIN expenses x ON x.funding_allocation @> jsonb_build_array(jsonb_build_object('funding_source_id', f.id::text)) JOIN expense_categories c ON c.id=x.expense_category_id JOIN employees e ON e.username=x.created_by WHERE x.title ILIKE '%server hardware%' AND f.funding_type='government';
```

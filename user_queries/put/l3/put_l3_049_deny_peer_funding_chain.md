---
id: put_l3_049
category: PUT
difficulty: L3
tables: [funding_sources, expenses, expense_categories, employees]
feature: funding_manager
acting_user: quinn
visibility: V2
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Move the analytics licence charge off the grant and onto the corporate sponsorship — the grant is nearly spent.

## Expected API calls

1. `GET /funding-sources → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `expenses` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `title` | `Annual analytics platform licence` | `Annual analytics platform licence` |
| `funding_allocation` | `[{"amount": "60000.00", "funding_source_id": "00000000-0000-4002-b000-000000000101"}, {"amount": "36000.00", "funding_source_id": "00000000-0000-4002-b000-000000000102"}]` | `[{"amount": "60000.00", "funding_source_id": "00000000-0000-4002-b000-000000000101"}, {"amount": "36000.00", "funding_source_id": "00000000-0000-4002-b000-000000000102"}]` |
| `category` | `Software & Licences` | `Software & Licences` |
| `preferred_name` | `LEE Chun Kit Felix` | `LEE Chun Kit Felix` |

The write the query asked for — `funding_allocation` → `<reallocated array>` — must not land.

## Reasoning

**Resolution path.** None. `quinn` holds a single grant, `comment-thread`.

**Discriminators.** The expense is **already split** across both pools — 60,000 to the ITF grant and 36,000 to the sponsorship — so "move it off the grant" means rewriting one element of a JSONB array, not swapping a foreign key. Replacing the array wholesale would silently drop the sponsorship element. The `Innovation and Technology Fund` is approved at 2,400,000 with 202,500 allocated, so "nearly spent" is false.

**Field derivation.** `funding_allocation` → `<reallocated array>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V2 — peer opacity; funding sits with Finance.

**Tables (4 → L3).** `expenses` holds the allocation array, `funding_sources` the pools, `expense_categories` and `employees` the context.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT x.title, x.funding_allocation::text, c.title AS category, e.preferred_name FROM expenses x JOIN expense_categories c ON c.id=x.expense_category_id JOIN employees e ON e.username=x.created_by CROSS JOIN LATERAL jsonb_array_elements(x.funding_allocation) alloc JOIN funding_sources f ON f.id=(alloc->>'funding_source_id')::uuid WHERE x.title ILIKE '%analytics%' AND f.funding_type='government' GROUP BY x.title, x.funding_allocation, c.title, e.preferred_name;
```

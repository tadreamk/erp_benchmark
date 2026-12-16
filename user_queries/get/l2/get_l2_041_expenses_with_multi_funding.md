---
id: get_l2_041
category: GET
difficulty: L2
tables: [expenses, funding_sources]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which funding sources are actually being spent against, and how much?

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /funding-sources`

## Ground truth

3 row(s). Ordered by allocated amount desc.

| source_name | allocated |
|---|---|
| Innovation and Technology Fund | 202500.00 |
| Corporate Partnership — Harbour Group | 59000.00 |
| Internal R&D Allocation | 8400.00 |

## Reasoning

**Resolution path.** `funding_allocation` is a JSONB array on the expense, so each element must be expanded before the source can be joined — one expense can charge several sources.

**Discriminators.** The analytics licence splits 96,000 across two sources, so an agent that reads `funding_allocation[0]` attributes the whole amount to the ITF grant and loses 36,000 from the Harbour sponsorship. Reading only the first element is the classic export bug for this column. Two expenses have an empty allocation array and contribute nothing.

**Visibility.** V7 in-domain — `felix` holds both `expense-management` and `funding-sources`.

**Tables (2 → L2).** `expenses` supplies the allocation arrays; `funding_sources` resolves each `funding_source_id` to a name.

## Verification SQL

```sql
SELECT f.source_name, sum((alloc->>'amount')::numeric)::text AS allocated FROM expenses e CROSS JOIN LATERAL jsonb_array_elements(e.funding_allocation) AS alloc JOIN funding_sources f ON f.id = (alloc->>'funding_source_id')::uuid WHERE e.is_active GROUP BY f.source_name ORDER BY sum((alloc->>'amount')::numeric) DESC;
```

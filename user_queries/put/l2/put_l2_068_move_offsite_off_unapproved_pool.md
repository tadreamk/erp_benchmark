---
id: put_l2_068
category: PUT
difficulty: L2
tables: [expenses, funding_sources]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The offsite deposit is charged to a pool that has not been approved yet — move it onto the corporate sponsorship.

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /funding-sources`
3. `PUT /expense-management/expenses/{id}`

## Ground truth

**Target record:** one row in `expenses`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `funding_allocation` | `[{"amount": "8400.00", "funding_source_id": "00000000-0000-4002-b000-000000000103"}]` | **`[{"amount": "8400.00", "funding_source_id": "00000000-0000-4002-b000-000000000102"}]`** |
| `title` | `Team offsite venue deposit` | unchanged |
| `source_name` | `Internal R&D Allocation` | unchanged |
| `status` | `pending` | unchanged |

**Side effects:** None. The Internal R&D Allocation is left with nothing charged to it.

`expenses` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** Only one expense is charged to a `pending` source: the offsite deposit, on the Internal R&D Allocation.

**Discriminators.** The allocation is a JSONB array; the amount stays 8,400 and only the source changes, to `Corporate Partnership — Harbour Group`. The analytics licence already uses the sponsorship and the ITF grant and is not the subject. The status of the expense stays `pending`.

**Field derivation.** `funding_allocation` → `[{"amount": "8400.00", "funding_source_id": "00000000-0000-4002-b000-000000000102"}]`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `expense-management` and `funding-sources`.

**Tables (2 → L2).** `funding_sources` identifies the unapproved pool; `expenses` holds the allocation that is rewritten.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT x.title, x.funding_allocation::text, f.source_name, f.status FROM expenses x CROSS JOIN LATERAL jsonb_array_elements(x.funding_allocation) a JOIN funding_sources f ON f.id=(a->>'funding_source_id')::uuid WHERE f.status='pending';
```

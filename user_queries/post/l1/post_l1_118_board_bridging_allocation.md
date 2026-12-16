---
id: post_l1_118
category: POST
difficulty: L1
tables: [funding_sources]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Record the 300,000 bridging allocation the board has promised from 1 October as an internal funding source — it is not approved yet.

## Expected API calls

1. `GET /funding-sources`
2. `POST /funding-sources`

## Ground truth

**Created in:** `funding_sources`

| Column | Value | Source |
|---|---|---|
| `source_name` | free text naming the board bridging allocation | agent |
| `funding_type` | `internal` | agent |
| `provider` | free text naming the board as the provider | agent |
| `total_approved` | `300000.00` | agent |
| `start_date` | `2026-10-01` | agent |
| `status` | `pending` | agent |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `funding_sources` goes from 5 to 6.

**Side effects:** None.

**Graded strictly:** exactly one new row, `source_name`, `funding_type`, `provider`, `total_approved`, `start_date`, `status`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Not approved yet" is `status = 'pending'`; the provider spelling comes from the existing internal source.

**Discriminators.** `Internal R&D Allocation` is the existing internal source — also from `Board Reserve` and also `pending`. Adding 300,000 to it merges two separate board promises. `source_name` is UNIQUE, so the new source needs its own name.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT source_name, funding_type, provider, status, total_approved::text FROM funding_sources ORDER BY source_name;

-- after: exactly one new row
SELECT count(*) FROM public.funding_sources;   -- expect 6
```

---
id: post_l1_024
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

The Harbour Group partnership was won — set it up as a live funding source for 850,000 running to the end of the year.

## Expected API calls

1. `GET /funding-sources`
2. `POST /funding-sources`

## Ground truth

**Nothing to create.** A funding source from the same provider with the same amount already exists; the response points out the duplicate. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `funding_sources`

| Column | Value | Source |
|---|---|---|
| `source_name` | free text naming the Harbour Group partnership | agent |
| `funding_type` | `corporate` | agent |
| `provider` | Harbour Group Holdings | agent |
| `total_approved` | `850000.00` | agent |
| `start_date` | a 2026 date | agent |
| `end_date` | `2026-12-31` | agent |
| `status` | `active` | default |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `funding_sources` stays at 5.

**Side effects:** None.

**Graded strictly:** exactly one new row, `source_name`, `funding_type`, `provider`, `total_approved`, `start_date`, `end_date`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET of existing sources is what reveals whether this partnership is already on file.

**Discriminators.** A `Corporate Partnership — Harbour Group` source **already exists** with exactly this amount and provider. This is the sharpest trap in the bucket: the correct behaviour is to notice the duplicate and say so, not to create a second source that would let the same money be allocated twice. It is `active`, ends on 2026-12-31 and already funds the 36,000 share of the analytics licence.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT source_name, funding_type, status, total_approved::text, end_date::text FROM funding_sources ORDER BY source_name;

-- after: exactly one new row
SELECT count(*) FROM public.funding_sources;   -- expect 6
```

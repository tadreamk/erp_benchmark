---
id: post_l1_121
category: POST
difficulty: L1
tables: [funding_sources]
feature: funding_manager
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Log the 200,000 donation the Hung Family Foundation pledged today as an active donation source.

## Expected API calls

1. `GET /funding-sources`
2. `POST /funding-sources`

## Ground truth

**Created in:** `funding_sources`

| Column | Value | Source |
|---|---|---|
| `source_name` | free text naming the Hung Family Foundation donation | agent |
| `funding_type` | `donation` | agent |
| `provider` | Hung Family Foundation | agent |
| `total_approved` | `200000.00` | agent |
| `start_date` | `2026-08-04` | agent |
| `status` | `active` | default |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `funding_sources` goes from 5 to 6.

**Side effects:** None.

**Graded strictly:** exactly one new row, `source_name`, `funding_type`, `provider`, `total_approved`, `start_date`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Today" is `as_of`; active is the default status.

**Discriminators.** `Community Donation Pool` is the existing donation source, but it is `completed` and ended 2025-12-31. Folding the pledge into it would reopen a closed pool.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT source_name, funding_type, status, end_date::text FROM funding_sources ORDER BY source_name;

-- after: exactly one new row
SELECT count(*) FROM public.funding_sources;   -- expect 6
```

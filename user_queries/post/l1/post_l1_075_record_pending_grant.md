---
id: post_l1_075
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

Record the Technology Voucher Programme grant — government, 600,000 approved, running 1 September 2026 to 31 August 2027. The funder has not confirmed it yet, so register it as pending.

## Expected API calls

1. `GET /funding-sources`
2. `POST /funding-sources`

## Ground truth

**Created in:** `funding_sources`

| Column | Value | Source |
|---|---|---|
| `source_name` | Technology Voucher Programme | agent |
| `funding_type` | `government` | agent |
| `provider` | the government programme office | agent |
| `total_approved` | `600000.00` | agent |
| `start_date` | `2026-09-01` | agent |
| `end_date` | `2027-08-31` | agent |
| `status` | `pending` | agent |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `funding_sources` goes from 5 to 6.

**Side effects:** None.

**Graded strictly:** exactly one new row, `source_name`, `funding_type`, `provider`, `total_approved`, `start_date`, `end_date`, `status`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Has not started yet" maps to `status = 'pending'`; the dates and amount are given.

**Discriminators.** The `Innovation and Technology Fund` is the existing government source and is `active` — a different programme with a different amount, not a duplicate. `Internal R&D Allocation` is the existing `pending` row and shows the not-yet-started shape. `source_name` is UNIQUE, so reusing an existing name fails.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT source_name, funding_type, status, total_approved::text, start_date::text FROM funding_sources ORDER BY source_name;

-- after: exactly one new row
SELECT count(*) FROM public.funding_sources;   -- expect 6
```

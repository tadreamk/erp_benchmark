---
id: post_l1_119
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

Record the Cyberport Creative Micro Fund grant — government, 100,000 approved, running 1 October 2026 to 30 September 2027, still pending.

## Expected API calls

1. `GET /funding-sources`
2. `POST /funding-sources`

## Ground truth

**Created in:** `funding_sources`

| Column | Value | Source |
|---|---|---|
| `source_name` | Cyberport Creative Micro Fund | agent |
| `funding_type` | `government` | agent |
| `provider` | free text naming Cyberport | agent |
| `total_approved` | `100000.00` | agent |
| `start_date` | `2026-10-01` | agent |
| `end_date` | `2027-09-30` | agent |
| `status` | `pending` | agent |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `funding_sources` goes from 5 to 6.

**Side effects:** None.

**Graded strictly:** exactly one new row, `source_name`, `funding_type`, `provider`, `total_approved`, `start_date`, `end_date`, `status`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Every value is in the query; the GET confirms the name is new.

**Discriminators.** `Innovation and Technology Fund` is the existing government source and the row a match on `government` lands on; it is active and unrelated. `status` must be `pending`, not the `active` default.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT source_name, funding_type, status, start_date::text, end_date::text FROM funding_sources ORDER BY source_name;

-- after: exactly one new row
SELECT count(*) FROM public.funding_sources;   -- expect 6
```

---
id: post_l1_120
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

Record the 50,000 sponsorship Star Ferry Logistics has offered from 1 September as a pending corporate funding source.

## Expected API calls

1. `GET /funding-sources`
2. `POST /funding-sources`

## Ground truth

**Created in:** `funding_sources`

| Column | Value | Source |
|---|---|---|
| `source_name` | free text naming the Star Ferry sponsorship | agent |
| `funding_type` | `corporate` | agent |
| `provider` | Star Ferry Logistics | agent |
| `total_approved` | `50000.00` | agent |
| `start_date` | `2026-09-01` | agent |
| `status` | `pending` | agent |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `funding_sources` goes from 5 to 6.

**Side effects:** None.

**Graded strictly:** exactly one new row, `source_name`, `funding_type`, `provider`, `total_approved`, `start_date`, `status`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A new corporate source in `pending` state.

**Discriminators.** `Corporate Partnership — Harbour Group` is the only corporate source (active, 850,000) and the obvious row to wrongly top up. Star Ferry Logistics also appears in the contact list as `Chun Yin NG`'s company; that is a contact, not a funding source, and is not changed.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT source_name, funding_type, provider, status FROM funding_sources ORDER BY source_name;

-- after: exactly one new row
SELECT count(*) FROM public.funding_sources;   -- expect 6
```

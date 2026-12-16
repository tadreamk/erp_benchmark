---
id: post_l2_084
category: POST
difficulty: L2
tables: [timesheet_workflows, contracts]
feature: timesheet
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Open the contractor's October timesheet cycle at the contract rate.

## Expected API calls

1. `GET /contracts`
2. `GET /timesheet`
3. `POST /timesheet`

## Ground truth

**Created in:** `timesheet_workflows`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `period_start_date` | `2026-10-01` | agent |
| `period_end_date` | `2026-10-31` | agent |
| `period_month` | `2026-10` | agent |
| `hourly_rate` | `260.00` | agent |
| `status` | `pending_entry` | default |
| `total_hours` | `0.00` | default |
| `created_by_username` | `felix` | server |

**Row count:** `timesheet_workflows` goes from 6 to 7.

**Side effects:** None.

**Graded strictly:** exactly one new row, `employee_username`, `period_start_date`, `period_end_date`, `period_month`, `hourly_rate`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The rate is not in the query: it comes from `mark`'s active contract.

**Discriminators.** `mark`'s cycles run March to August; October has none, and September is not on file either — the query asks for October only. `mark`'s rejected unpaid leave for 5–9 October does not shorten the cycle.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `timesheet`.

**Tables (2 → L2).** `contracts` gives the rate; `timesheet_workflows` is the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.period_month, t.status::text, c.hourly_rate::text AS contract_rate FROM timesheet_workflows t JOIN contracts c ON c.username=t.employee_username AND c.is_active ORDER BY t.period_month;

-- after: exactly one new row
SELECT count(*) FROM public.timesheet_workflows;   -- expect 7
```

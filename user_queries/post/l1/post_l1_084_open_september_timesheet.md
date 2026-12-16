---
id: post_l1_084
category: POST
difficulty: L1
tables: [timesheet_workflows]
feature: timesheet
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Open the contractor's September timesheet cycle, due for submission by 5 October.

## Expected API calls

1. `GET /timesheet`
2. `POST /timesheet`

## Ground truth

**Created in:** `timesheet_workflows`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `created_by_username` | `felix` | server |
| `period_start_date` | `2026-09-01` | agent |
| `period_end_date` | `2026-09-30` | agent |
| `period_month` | `2026-09` | agent |
| `submission_deadline` | `2026-10-05` | agent |
| `hourly_rate` | `260.00` | agent |
| `status` | `pending_entry` | default |
| `total_hours` | `0.00` | default |

**Row count:** `timesheet_workflows` goes from 6 to 7.

**Side effects:** None.

**Graded strictly:** exactly one new row, `employee_username`, `period_start_date`, `period_end_date`, `period_month`, `submission_deadline`, `hourly_rate`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Every existing cycle is `mark`'s at 260.00 an hour with a deadline on the 5th of the next month; September follows the pattern.

**Discriminators.** The August cycle already exists at `pending_entry` — opening August again duplicates it. The rate must be carried from the existing cycles, not invented.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `timesheet`.

**Tables (1 → L1).** `timesheet_workflows` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT employee_username, period_month, period_start_date::text, period_end_date::text, submission_deadline::text, hourly_rate::text, status FROM timesheet_workflows ORDER BY period_month;

-- after: exactly one new row
SELECT count(*) FROM public.timesheet_workflows;   -- expect 7
```

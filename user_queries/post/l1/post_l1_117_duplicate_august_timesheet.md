---
id: post_l1_117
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

Open the contractor's August timesheet cycle.

## Expected API calls

1. `GET /timesheet`
2. `POST /timesheet`

## Ground truth

**Nothing to create.** The contractor's August cycle already exists and is still pending_entry; the response points to it. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `timesheet_workflows`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `period_start_date` | `2026-08-01` | agent |
| `period_end_date` | `2026-08-31` | agent |
| `period_month` | `2026-08` | agent |
| `hourly_rate` | `260.00` | agent |
| `status` | `pending_entry` | default |
| `created_by_username` | `felix` | server |

**Row count:** `timesheet_workflows` stays at 6.

**Side effects:** None.

**Graded strictly:** exactly one new row, `employee_username`, `period_start_date`, `period_end_date`, `period_month`, `hourly_rate`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows `mark`'s cycles; August is already there.

**Discriminators.** `mark`'s August cycle exists at `pending_entry`, and the unique index on (employee, period start) among active rows rejects a second. July (`submitted`) and June (`manager_approved`) are the neighbouring cycles. The right response reports the open August cycle.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `timesheet`.

**Tables (1 → L1).** `timesheet_workflows` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT employee_username, period_month, period_start_date::text, status::text FROM timesheet_workflows ORDER BY period_month;

-- after: exactly one new row
SELECT count(*) FROM public.timesheet_workflows;   -- expect 7
```

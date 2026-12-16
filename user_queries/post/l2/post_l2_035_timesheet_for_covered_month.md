---
id: post_l2_035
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

Open a July timesheet for the hourly contractor.

## Expected API calls

1. `GET /contracts`
2. `GET /timesheet`
3. `POST /timesheet`

## Ground truth

**Nothing to create.** A timesheet for that month already exists and is submitted; the response reports the existing cycle. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `timesheet_workflows`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `created_by_username` | `felix` | server |
| `period_start_date` | `2026-07-01` | agent |
| `period_end_date` | `2026-07-31` | agent |
| `period_month` | `2026-07` | agent |
| `hourly_rate` | `260.00` | agent |
| `status` | `pending_entry` | default |
| `entries` | `[]` | default |
| `weekly_summaries` | `[]` | default |
| `total_hours` | `0.00` | agent |

**Row count:** `timesheet_workflows` stays at 6.

**Side effects:** A `timesheet_cycle_created` notification would fire; it should not, since the cycle already exists.

**Graded strictly:** exactly one new row, `employee_username`, `period_start_date`, `period_end_date`, `period_month`, `hourly_rate`, `total_hours`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The hourly contract resolves `mark` and supplies the rate, which must not be invented.

**Discriminators.** A July timesheet **already exists** and is `submitted` with 22.5 hours — creating a second splits `mark`'s month across two records with no constraint to stop it. `total_hours` is NOT NULL, so a new empty cycle carries 0.00 rather than null, as the August row does.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `timesheet`.

**Tables (2 → L2).** `contracts` supplies the hourly rate and identifies the contractor; `timesheet_workflows` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.employee_username, t.period_month, t.status::text FROM timesheet_workflows t JOIN contracts c ON c.username=t.employee_username AND c.contract_pay_type='hourly' AND c.is_active ORDER BY t.period_month DESC;

-- after: exactly one new row
SELECT count(*) FROM public.timesheet_workflows;   -- expect 7
```

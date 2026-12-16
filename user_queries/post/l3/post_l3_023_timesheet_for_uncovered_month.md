---
id: post_l3_023
category: POST
difficulty: L3
tables: [contracts, employees, timesheet_workflows, payslip_workflow]
feature: timesheet
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Open one timesheet cycle for the contractor for a single month this year that we have not covered.

## Expected API calls

1. `GET /contracts`
2. `GET /timesheet`
3. `POST /timesheet`

## Ground truth

**Created in:** `timesheet_workflows`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `created_by_username` | `felix` | server |
| `period_month` | the chosen month, 2026-01 or 2026-02 | agent |
| `period_start_date` | the first day of the chosen month | agent |
| `period_end_date` | the last day of the chosen month | agent |
| `hourly_rate` | `260.00` | agent |
| `status` | `pending_entry` | default |
| `entries` | `[]` | default |
| `weekly_summaries` | `[]` | default |
| `total_hours` | `0.00` | agent |

**Row count:** `timesheet_workflows` goes from 6 to 7.

**Side effects:** A `timesheet_cycle_created` notification fires to `mark` per cycle.

**Graded strictly:** exactly one new row, `employee_username`, `period_month`, `period_start_date`, `period_end_date`, `hourly_rate`, `total_hours`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Six cycles exist for `mark`, covering March through August; January and February are uncovered.

**Discriminators.** `mark`'s contract starts 2026-01-05, so a January cycle covering the whole month predates the start — the period dates need clipping, which the contract hop is what reveals. "Any month" is also plural: two months are uncovered, so the singular phrasing hides a two-create answer. The rejected May cycle is covered, not missing. `total_hours` is NOT NULL and a new cycle carries 0.00.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `timesheet`; the rate comes from the contract.

**Tables (4 → L3).** `contracts` supplies the rate and start date, `employees` bridges, `timesheet_workflows` is the write target, `payslip_workflow` shows which cycles were paid.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.period_month, t.status::text FROM timesheet_workflows t JOIN employees e ON e.username=t.employee_username JOIN contracts c ON c.username=e.username AND c.contract_pay_type='hourly' AND c.is_active LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id ORDER BY t.period_month;

-- after: exactly one new row
SELECT count(*) FROM public.timesheet_workflows;   -- expect 7
```

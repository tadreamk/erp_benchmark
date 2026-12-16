---
id: post_l2_045
category: POST
difficulty: L2
tables: [payslip_workflow, timesheet_workflows, templates]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Generate the hourly payslip off the timesheet that has been signed off.

## Expected API calls

1. `GET /timesheet`
2. `GET /document-templates`
3. `GET /payslip`
4. `POST /payslip`

## Ground truth

**Nothing to create.** The signed-off (confirmed) March timesheet already has a completed payslip, and the unique index forbids a second for the same person and month; the response reports the existing one. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `payslip_workflow`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `payroll_month` | `2026-03` | agent |
| `template_id` | the Hourly Payslip template id | agent |
| `timesheet_workflow_id` | the confirmed timesheet id | agent |
| `field_values` | total_hours and hourly_rate carried from the timesheet | agent |
| `status` | `pending_payment` | default |
| `created_by` | `felix` | server |

**Row count:** `payslip_workflow` stays at 6.

**Side effects:** None — the insert is rejected by the unique index.

**Graded strictly:** exactly one new row, `employee_username`, `payroll_month`, `template_id`, `timesheet_workflow_id`, `field_values`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The confirmed timesheet supplies the month, the hours and the rate; the template must be the hourly one.

**Discriminators.** A payslip for that timesheet **already exists** and is `completed` — and `uq_payslip_workflow_active_month` would reject a second for the same person and month anyway. `mark`'s June timesheet is `manager_approved` (signed off by `sally`) but not yet `confirmed`, which makes it the tempting reading of "signed off". Using the monthly `Payslip` template instead of `Hourly Payslip` inserts cleanly with the wrong field set, since the hourly template expects `total_hours` and `hourly_rate` rather than `salary_amount`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `payslip` and `timesheet`.

**Tables (3 → L2).** `timesheet_workflows` supplies the source cycle, `templates` the hourly template id, `payslip_workflow` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.id::text, t.employee_username, t.period_month, t.status::text, t.total_hours::text, t.hourly_rate::text FROM timesheet_workflows t WHERE t.status='confirmed';

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 7
```

---
id: post_l3_069
category: POST
difficulty: L3
tables: [payslip_workflow, timesheet_workflows, contracts, templates]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Generate the hourly payslip for the contractor's April timesheet, which has already been paid.

## Expected API calls

1. `GET /timesheet`
2. `GET /payslip`
3. `GET /document-templates`
4. `POST /payslip`

## Ground truth

**Created in:** `payslip_workflow`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `payroll_month` | `2026-04` | agent |
| `template_id` | the Hourly Payslip template id | agent |
| `timesheet_workflow_id` | the April timesheet id | agent |
| `status` | `pending_payment` | default |

**Row count:** `payslip_workflow` goes from 6 to 7.

**Side effects:** None.

**Graded strictly:** exactly one new row, `employee_username`, `payroll_month`, `template_id`, `timesheet_workflow_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** April is `paid` with 24 hours and has no payslip; the template is the one March's hourly slip uses.

**Discriminators.** March is the only cycle with a payslip already. June is `manager_approved` and July `submitted` — neither is the April cycle. `Payslip`, the monthly template, is the wrong one for an hourly contractor.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `payslip` and `timesheet`.

**Tables (4 → L3).** `contracts` confirms the hourly contractor, `timesheet_workflows` the April cycle, `templates` the template id, `payslip_workflow` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.period_month, t.status::text, t.total_hours::text, p.payroll_month AS payslip_month, tp.title AS template FROM timesheet_workflows t JOIN contracts c ON c.username=t.employee_username AND c.is_active LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id LEFT JOIN templates tp ON tp.id=p.template_id ORDER BY t.period_month;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 7
```

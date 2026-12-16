---
id: post_l3_048
category: POST
difficulty: L3
tables: [contracts, timesheet_workflows, payslip_workflow, templates]
feature: payslip
acting_user: felix
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Generate payslips for every confirmed timesheet that does not have one yet.

## Expected API calls

1. `GET /timesheet`
2. `GET /contracts`
3. `GET /payslip`
4. `GET /document-templates`
5. `POST /payslip`

## Ground truth

**Nothing to create.** No staff member qualifies once the conditions are applied; nothing is created. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `payslip_workflow`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `payroll_month` | from the timesheet period | agent |
| `template_id` | the Hourly Payslip template id | agent |
| `timesheet_workflow_id` | the source timesheet id | agent |
| `status` | `pending_payment` | default |

**Row count:** `payslip_workflow` stays at 6.

**Side effects:** None — no payslip is created.

**Graded strictly:** exactly one new row, `employee_username`, `payroll_month`, `template_id`, `timesheet_workflow_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** One timesheet is `confirmed` — `mark`'s March cycle — and it already has a payslip.

**Discriminators.** **Zero rows qualify** — the March cycle is the only `confirmed` one and its payslip is `completed`. The `paid` April cycle has no payslip, which looks like the gap the query describes, but `paid` is not `confirmed` and only a confirmed timesheet drives a payslip. Acting on it would also breach `uq_payslip_workflow_active_month` if the month collided.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `felix` holds `payslip` and `timesheet`.

**Tables (4 → L3).** `contracts` the hourly staff, `timesheet_workflows` the confirmed cycles, `payslip_workflow` the anti-join and write target, `templates` the hourly template.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.id::text, t.employee_username, t.period_month, t.status::text, count(p.id)::text AS payslips FROM timesheet_workflows t JOIN contracts c ON c.username=t.employee_username AND c.contract_pay_type='hourly' AND c.is_active LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id LEFT JOIN templates tp ON tp.id=p.template_id WHERE t.status='confirmed' GROUP BY t.id, t.employee_username, t.period_month, t.status;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 7
```

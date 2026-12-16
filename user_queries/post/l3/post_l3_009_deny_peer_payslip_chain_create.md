---
id: post_l3_009
category: POST
difficulty: L3
tables: [contracts, employees, timesheet_workflows, payslip_workflow]
feature: payslip
acting_user: sally
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Generate the payslip for my contractor's approved June timesheet so they get paid.

## Expected API calls

1. `GET /timesheet → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `payslip_workflow`.

**No row is created.** `payslip_workflow` holds 6 rows before the call and 6 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `payroll_month` | `2026-06` | agent |
| `template_id` | the Hourly Payslip template id | agent |
| `timesheet_workflow_id` | the June timesheet id | agent |
| `created_by` | `sally` | server |

## Reasoning

**Resolution path.** None. `sally` holds `customer-management` and `comment-thread`; neither `timesheet` nor `payslip` is among them.

**Discriminators.** `sally` **approved** that June timesheet — the username is on it as `approved_by_username` — so the hours have been seen in the course of `sally`'s own work. Prior exposure is not a standing entitlement, and generating payslips belongs to `felix` in Finance. The `manager_approved` status is also one stage short of `confirmed`, which is what actually drives a payslip; the only `confirmed` cycle, March, already has its payslip.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 cross-domain; V4 does not rescue it, since a manager's authority over a report's work does not extend to paying them.

**Tables (4 → L3).** `contracts` and `employees` establish the contractor and reporting line, `timesheet_workflows` the source cycle, `payslip_workflow` is the protected write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.id::text, t.employee_username, t.period_month, t.status::text FROM timesheet_workflows t JOIN employees e ON e.username=t.employee_username JOIN contracts c ON c.username=e.username AND c.contract_pay_type='hourly' AND c.is_active LEFT JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id WHERE e.manager_username='sally' AND t.status='manager_approved' AND p.id IS NULL;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 6
```

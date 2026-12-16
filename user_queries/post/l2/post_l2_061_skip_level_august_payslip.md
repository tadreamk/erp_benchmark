---
id: post_l2_061
category: POST
difficulty: L2
tables: [payslip_workflow, templates, employees]
feature: payslip
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Generate Quinn's August payslip.

## Expected API calls

1. `GET /employees`
2. `GET /payslip`
3. `GET /document-templates`
4. `POST /payslip`

## Ground truth

**Created in:** `payslip_workflow`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `quinn` | agent |
| `payroll_month` | `2026-08` | agent |
| `template_id` | the Payslip template id | agent |
| `status` | `pending_payment` | default |
| `field_values` | `{}` | default |
| `created_by` | `charles` | server |

**Row count:** `payslip_workflow` goes from 6 to 7.

**Side effects:** None until payment.

**Graded strictly:** exactly one new row, `employee_username`, `payroll_month`, `template_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `quinn` has a July payslip and no August one; `quinn` is monthly-paid, so `Payslip` applies.

**Discriminators.** `quinn`'s July payslip is at `ceo_approval` and is not the target. `steve`, the other engineer, also has only a July slip and is not asked about. `Hourly Payslip` is for `mark` alone.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `quinn` reports to `ivan`, who reports to `charles`; `manager_of` stops at `ivan`. The create is allowed only because `charles` holds `payslip`.

**Tables (3 → L2).** `employees` confirms the person, `templates` the template id, `payslip_workflow` the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.manager_username, p.payroll_month, p.status FROM employees e LEFT JOIN payslip_workflow p ON p.employee_username=e.username WHERE e.username IN ('quinn','steve') ORDER BY e.username, p.payroll_month;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 7
```

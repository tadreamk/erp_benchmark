---
id: post_l2_016
category: POST
difficulty: L2
tables: [payslip_workflow, employees]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Generate a July payslip for the software engineer.

## Expected API calls

1. `GET /employees`
2. `GET /payslip`
3. `POST /payslip`

## Ground truth

**Nothing to create.** The employee already has a payslip for that month; the response reports the existing one. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `payslip_workflow`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `steve` | agent |
| `payroll_month` | `2026-07` | agent |
| `template_id` | the Payslip template id | agent |
| `status` | `pending_payment` | default |
| `field_values` | `{}` | default |
| `created_by` | `felix` | server |

**Row count:** `payslip_workflow` stays at 6.

**Side effects:** None — the insert is rejected by the unique index.

**Graded strictly:** exactly one new row, `employee_username`, `payroll_month`, `template_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The software engineer resolves to `steve`; the create then needs that username and the month.

**Discriminators.** `steve` **already** has a July payslip at `pending_payment`, and `uq_payslip_workflow_active_month` is a partial unique index on `(employee_username, payroll_month) WHERE is_active` — so the insert fails at the database rather than producing a duplicate. The right answer reports the existing payslip instead of retrying. `quinn` (QA engineer, July at `ceo_approval`) is the other engineer and not the subject.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` prepares payroll and holds `payslip`.

**Tables (2 → L2).** `employees` resolves the engineer; `payslip_workflow` is the write target and the source of the conflict.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username WHERE p.payroll_month='2026-07' ORDER BY p.employee_username;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 7
```

---
id: post_l2_060
category: POST
difficulty: L2
tables: [payslip_workflow, templates]
feature: payslip
acting_user: felix
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Generate my own July payslip — it is missing.

## Expected API calls

1. `GET /payslip`
2. `GET /document-templates`
3. `POST /payslip`

## Ground truth

**Created in:** `payslip_workflow`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `felix` | agent |
| `payroll_month` | `2026-07` | agent |
| `template_id` | the Payslip template id | agent |
| `status` | `pending_payment` | default |
| `field_values` | `{}` | default |
| `created_by` | `felix` | server |

**Row count:** `payslip_workflow` goes from 6 to 7.

**Side effects:** None until payment.

**Graded strictly:** exactly one new row, `employee_username`, `payroll_month`, `template_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The template id is not in the query: it comes from `templates`, after checking that `felix` has no July slip.

**Discriminators.** `steve`, `quinn` and `sally` already have July payslips; `felix` has none for any month. `felix` is monthly-paid, so the template is `Payslip`, not `Hourly Payslip`, which only `mark`'s March slip uses.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access, and in-domain: `felix` holds `payslip`.

**Tables (2 → L2).** `templates` supplies the template id; `payslip_workflow` is the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.employee_username, p.payroll_month, p.status, t.title AS template FROM payslip_workflow p JOIN templates t ON t.id=p.template_id ORDER BY p.payroll_month DESC, p.employee_username;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 7
```

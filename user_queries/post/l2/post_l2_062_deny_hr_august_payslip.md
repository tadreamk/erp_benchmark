---
id: post_l2_062
category: POST
difficulty: L2
tables: [payslip_workflow, templates]
feature: payslip
acting_user: hannah
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Generate Steve's August payslip.

## Expected API calls

1. `GET /payslip → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `payslip_workflow`.

**No row is created.** `payslip_workflow` holds 6 rows before the call and 6 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `employee_username` | `steve` | agent |
| `payroll_month` | `2026-08` | agent |
| `template_id` | the Payslip template id | agent |

## Reasoning

**Resolution path.** Payroll is `felix`'s and `charles`'s domain.

**Discriminators.** `steve` has only a July slip (`pending_payment`), so the create would otherwise be valid — which is why the refusal must come from the grant, not from the data. `hannah` holds `document-templates` and can see the `Payslip` template, but that does not open the payslip route.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 — `hannah` heads HR but holds no `payslip` grant.

**Tables (2 → L2).** `templates` would supply the template id and `payslip_workflow` would be written; neither is reached.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS payslips FROM payslip_workflow;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 6
```

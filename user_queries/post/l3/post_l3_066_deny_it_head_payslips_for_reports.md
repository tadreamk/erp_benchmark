---
id: post_l3_066
category: POST
difficulty: L3
tables: [payslip_workflow, contracts, employees, templates]
feature: payslip
acting_user: ivan
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Generate August payslips for my two reports.

## Expected API calls

1. `GET /payslip → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `payslip_workflow`.

**No row is created.** `payslip_workflow` holds 6 rows before the call and 6 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `employee_username` | steve and quinn | agent |
| `payroll_month` | `2026-08` | agent |
| `template_id` | the Payslip template id | agent |

## Reasoning

**Resolution path.** Payslips are payroll's; managing someone does not open their pay.

**Discriminators.** `steve` and `quinn` both have July slips and no August one, so the create would otherwise be valid — the refusal comes from the grant. Compensation is manager-opaque: `ivan` may see what the two are doing, not what they earn.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 — `ivan` heads IT and holds no `payslip` grant.

**Tables (4 → L3).** `employees`, `contracts` and `templates` would resolve the two people and the template, and `payslip_workflow` would be written; none is reached.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS payslips FROM payslip_workflow;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 6
```

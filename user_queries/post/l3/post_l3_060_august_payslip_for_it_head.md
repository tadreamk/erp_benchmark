---
id: post_l3_060
category: POST
difficulty: L3
tables: [payslip_workflow, contracts, company_roles, templates]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Create the August payslip for the head of IT.

## Expected API calls

1. `GET /company-roles`
2. `GET /contracts`
3. `GET /document-templates`
4. `POST /payslip`

## Ground truth

**Created in:** `payslip_workflow`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `ivan` | agent |
| `payroll_month` | `2026-08` | agent |
| `template_id` | the Payslip template id | agent |
| `status` | `pending_payment` | default |
| `field_values` | `{}` | default |
| `created_by` | `felix` | server |

**Row count:** `payslip_workflow` goes from 6 to 7.

**Side effects:** None until payment.

**Graded strictly:** exactly one new row, `employee_username`, `payroll_month`, `template_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `head_of_it` is resolved from `company_roles`; the active contract shows monthly pay, so the template is `Payslip`.

**Discriminators.** `head_of_it` is `ivan`, whose last slip is June (`completed`); there is no July or August slip for `ivan`. `hannah` holds two head roles and `felix` holds `head_of_finance` — neither is IT. `Hourly Payslip` is only for `mark`'s hourly contract.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `payslip`.

**Tables (4 → L3).** `company_roles` gives the person, `contracts` the pay type, `templates` the template id, `payslip_workflow` the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.role_title, r.username, c.contract_pay_type, (SELECT count(*) FROM payslip_workflow p WHERE p.employee_username=r.username AND p.payroll_month='2026-08')::text AS august_slips FROM company_roles r JOIN contracts c ON c.username=r.username AND c.is_active WHERE r.is_active ORDER BY r.role_title;

-- after: exactly one new row
SELECT count(*) FROM public.payslip_workflow;   -- expect 7
```

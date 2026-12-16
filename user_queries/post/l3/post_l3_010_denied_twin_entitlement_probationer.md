---
id: post_l3_010
category: POST
difficulty: L3
tables: [contracts, employees, leave_entitlements, company_roles]
feature: employee
acting_user: steve
visibility: V1
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Anyone still on probation who has no annual entitlement should get one pro-rated to their contract allowance.

## Expected API calls

1. `GET /leave-management/entitlements → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `leave_entitlements`.

**No row is created.** `leave_entitlements` holds 17 rows before the call and 17 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `employee_username` | none — nobody qualifies even for an entitled caller | agent |
| `leave_type` | `annual` | agent |
| `amount` | the contract allowance | agent |

## Reasoning

**Resolution path.** None. `steve` holds only `comment-thread`; `leave-management` is not among them.

**Discriminators.** The **denied half of a matched pair** with the identical instruction given by `hannah`, which is allowed. `steve` is the only person still on probation (until 2026-09-01), so self-access covers `steve`'s own entitlement — which already exists at 15 days. That partial overlap is the trap: being in the population does not confer authority over it. `mark` lacks an annual entitlement but is not on probation, so even the entitled caller creates nothing.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 for the caller's own row, denied for the population. Its partner is the same instruction given by `hannah`, allowed.

**Tables (4 → L3).** `contracts` the probation window, `employees` the roster, `leave_entitlements` the protected write target, `company_roles` the authority question.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, c.annual_leave_days::text, c.probation_end_date::text FROM employees e JOIN contracts c ON c.username=e.username AND c.is_active LEFT JOIN company_roles cr ON cr.username=e.username AND cr.is_active WHERE e.is_active AND c.probation_end_date > DATE '2026-08-04' AND NOT EXISTS (SELECT 1 FROM leave_entitlements ent WHERE ent.employee_username=e.username AND ent.leave_type='annual');

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 17
```

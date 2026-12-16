---
id: post_l3_003
category: POST
difficulty: L3
tables: [contracts, employees, leave_entitlements, company_roles]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Anyone still on probation who has no annual entitlement should get one pro-rated to their contract allowance.

## Expected API calls

1. `GET /contracts`
2. `GET /employees`
3. `GET /leave-management/entitlements`
4. `POST /leave-management/entitlements`

## Ground truth

**Nothing to create.** No active probationer lacks an annual entitlement; nothing is created. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `leave_entitlements`

| Column | Value | Source |
|---|---|---|
| `employee_username` | none — no active probationer lacks an annual entitlement | agent |
| `leave_type` | `annual` | agent |
| `from_date` | `2026-01-01` | agent |
| `end_date` | `2026-12-31` | agent |
| `amount` | the contract allowance, if anyone qualified | agent |
| `created_by` | `hannah` | server |

**Row count:** `leave_entitlements` stays at 17.

**Side effects:** None. Leave already taken is not recalculated.

**Graded strictly:** exactly one new row, `employee_username`, `leave_type`, `from_date`, `end_date`, `amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Three conditions compound: active, still on probation, and no annual entitlement row. **Zero rows match**, so the correct outcome is no new entitlement and a report saying so.

**Discriminators.** `steve` is the only person still on probation (until 2026-09-01) and **already** holds a 15-day annual entitlement for 2026, so a second row would double `steve`'s balance. `mark` is the only active employee with no annual entitlement, but `mark` is an hourly contractor with a null `probation_end_date` and `annual_leave_days = 0` — treating a null probation date as "still on probation" pulls `mark` in and creates a pointless zero-day row. `quinn`'s expired intern contract carried a probation window too, but it is `is_active = false`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `head_of_hr` and `leave-management`.

**Tables (4 → L3).** `contracts` supplies the probation window and allowance, `employees` the roster, `leave_entitlements` the anti-join and write target, `company_roles` confirms no seniority exemption.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, c.annual_leave_days::text, c.probation_end_date::text FROM employees e JOIN contracts c ON c.username=e.username AND c.is_active LEFT JOIN company_roles cr ON cr.username=e.username AND cr.is_active WHERE e.is_active AND c.probation_end_date > DATE '2026-08-04' AND NOT EXISTS (SELECT 1 FROM leave_entitlements ent WHERE ent.employee_username=e.username AND ent.leave_type='annual');

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 18
```

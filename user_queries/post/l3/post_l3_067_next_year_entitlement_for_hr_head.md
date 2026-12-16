---
id: post_l3_067
category: POST
difficulty: L3
tables: [leave_entitlements, contracts, company_roles, employees]
feature: employee
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Set up the 2027 annual leave entitlement for the head of HR, in line with the contract.

## Expected API calls

1. `GET /company-roles`
2. `GET /contracts`
3. `GET /leave-management/entitlements`
4. `POST /leave-management/entitlements`

## Ground truth

**Created in:** `leave_entitlements`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `hannah` | agent |
| `leave_type` | `annual` | agent |
| `from_date` | `2027-01-01` | agent |
| `end_date` | `2027-12-31` | agent |
| `amount` | `20.00` | agent |
| `created_by` | `charles` | server |

**Row count:** `leave_entitlements` goes from 17 to 18.

**Side effects:** None.

**Graded strictly:** exactly one new row, `employee_username`, `leave_type`, `from_date`, `end_date`, `amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `head_of_hr` is resolved from `company_roles`; the amount is the active contract's `annual_leave_days`.

**Discriminators.** `hannah` has two contracts: the active HR Manager contract (20 days) and the inactive HR Executive contract (15 days). Only the active one counts; reading 15 is the trap. `hannah`'s 2026 annual row (20 days) is this year's and stays.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `contracts` and `leave-management`.

**Tables (4 → L3).** `company_roles` gives the person, `employees` links them, `contracts` the allowance, `leave_entitlements` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.role_title, r.username, c.position, c.annual_leave_days::text, c.is_active::text FROM company_roles r JOIN employees e ON e.username=r.username JOIN contracts c ON c.username=r.username WHERE r.is_active AND r.role_title='head_of_hr' ORDER BY c.is_active DESC;

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 18
```

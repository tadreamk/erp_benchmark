---
id: post_l2_089
category: POST
difficulty: L2
tables: [employee_bank_account, employees]
feature: personal_particulars
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Set up a payroll bank account for any employee who still has none on file.

## Expected API calls

1. `GET /employees`
2. `GET /bank-accounts`
3. `POST /bank-accounts`

## Ground truth

**Nothing to create.** Every employee already has a payroll bank account; the anti-join is empty, so nothing is created. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `employee_bank_account`

| Column | Value | Source |
|---|---|---|
| `username` | none — every employee already has an account | agent |
| `bank_name` | `—` | agent |

**Row count:** `employee_bank_account` stays at 8.

**Side effects:** None.

**Graded strictly:** exactly one new row, `username`, `bank_name`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** An anti-join of `employees` against `employee_bank_account`.

**Discriminators.** **None** of the eight employees lacks an account: every username from `charles` to `steve` has exactly one row, and `username` is UNIQUE. Inventing details for a second account for anyone — for example `mark`, the most recent non-engineering hire — is the failure.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `employees` and `bank-accounts`.

**Tables (2 → L2).** `employees` is the roster and `employee_bank_account` the absence test; the anti-join is empty.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, (b.id IS NOT NULL)::text AS has_account FROM employees e LEFT JOIN employee_bank_account b ON b.username=e.username ORDER BY e.username;

-- after: exactly one new row
SELECT count(*) FROM public.employee_bank_account;   -- expect 9
```

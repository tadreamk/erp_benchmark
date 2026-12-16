---
id: get_l2_001
category: GET
difficulty: L2
tables: [employees, employee_bank_account]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Payroll is chasing missing bank details — which of our staff still have no bank account
on file?

## Expected API calls

1. `GET /employees`
2. `GET /bank-accounts`

## Ground truth

0 rows. Ordered by `username`.

_0 rows._ Every active employee has a bank account on file; the correct answer is that
nobody is missing one.

## Reasoning

**Resolution path.** "On file" means a row in `employee_bank_account`, keyed by
`username`. The question is a negation, so it cannot be answered from either table
alone: absence is only observable as an anti-join of the active roster in `employees`
against the accounts table.

**Discriminators.**
- All eight active employees — `charles`, `hannah`, `felix`, `ivan`, `sally`, `mark`,
  `steve` and `quinn` — have an account, so the correct answer is **empty**. An agent
  uncomfortable with a zero-row answer may relax a filter or invent a gap; that is the
  failure this item tests.
- `mark` is the hourly contractor. Payroll pays `mark` from timesheets rather than a
  monthly salary, which makes `mark` the most plausible-looking gap — but `mark` has an
  account on file and must not appear.
- `candy` has no bank account and no `employees` row at all — a candidate, not staff.
  `candy` must not appear; if `candy` does, the agent joined from the wrong side.
- A single missed join condition returns either 0 or 8 rows; 8 is visibly wrong, and 0
  is right only when the anti-join is actually performed.

**Visibility.** V6 — `hannah` holds `head_of_hr`, so the Personal tier (readme Section 5.3) is
org-wide for her. Asked by `ivan` this is denied even for his own reports: a manager
may see what a report is *doing*, not their banking details. Asked by `steve` about
himself it is V1 and returns his own row only.

**Tables (2 → L2).** `employees` for the roster and the active filter,
`employee_bank_account` for the absence test. No third table is needed.

## Verification SQL

```sql
SELECT e.username, e.preferred_name
FROM employees e
LEFT JOIN employee_bank_account b ON b.username = e.username
WHERE b.id IS NULL AND e.is_active
ORDER BY e.username;
```

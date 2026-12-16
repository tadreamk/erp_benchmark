---
id: post_l2_001
category: POST
difficulty: L2
tables: [leave_entitlements, employees]
feature: leave_management
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Whoever on the active roster has no annual leave entitlement for this year should be given the standard fifteen days.

## Expected API calls

1. `GET /employees`
2. `GET /leave-management/entitlements`
3. `POST /leave-management/entitlements`

## Ground truth

**Created in:** `leave_entitlements`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `leave_type` | `annual` | agent |
| `from_date` | `2026-01-01` | agent |
| `end_date` | `2026-12-31` | agent |
| `amount` | `15.00` | agent |
| `created_by` | `hannah` | server |

**Row count:** `leave_entitlements` goes from 17 to 18.

**Side effects:** None. Leave already taken is not retrospectively deducted.

**Graded strictly:** exactly one new row, `employee_username`, `leave_type`, `from_date`, `end_date`, `amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** An anti-join across the active roster: seven of the eight people hold a 2026 annual entitlement, one does not.

**Discriminators.** The one row the anti-join returns is `mark`, who is on an hourly contract with `annual_leave_days = 0` — granting fifteen days contradicts that contract, and the query's blanket phrasing hides it. The right answer creates the row only after flagging the conflict, or declines it. `felix` and `hannah` also hold 2025 annual rows; those are last year's and do not satisfy the test, so matching on `leave_type` alone without `from_date` would wrongly treat the roster as fully covered.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `head_of_hr`; granting entitlement is hers alone.

**Tables (2 → L2).** `employees` supplies the roster and the active filter; `leave_entitlements` is both the absence test and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.preferred_name FROM employees e WHERE e.is_active AND NOT EXISTS (SELECT 1 FROM leave_entitlements ent WHERE ent.employee_username=e.username AND ent.leave_type='annual' AND ent.from_date='2026-01-01') ORDER BY e.username;

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 18
```

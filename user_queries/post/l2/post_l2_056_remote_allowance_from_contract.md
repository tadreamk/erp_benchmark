---
id: post_l2_056
category: POST
difficulty: L2
tables: [leave_entitlements, contracts]
feature: leave_management
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give Mark a 2026 remote-work allowance in line with Mark's contract.

## Expected API calls

1. `GET /contracts`
2. `GET /leave-management/entitlements`
3. `POST /leave-management/entitlements`

## Ground truth

**Created in:** `leave_entitlements`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `leave_type` | `remote_work` | agent |
| `from_date` | `2026-01-01` | agent |
| `end_date` | `2026-12-31` | agent |
| `amount` | `24.00` | agent |
| `created_by` | `charles` | server |

**Row count:** `leave_entitlements` goes from 17 to 18.

**Side effects:** None.

**Graded strictly:** exactly one new row, `employee_username`, `leave_type`, `from_date`, `end_date`, `amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `contracts.remote_work_days` is a monthly figure: every other active contract's yearly remote-work entitlement is twelve times it (2 → 24, 3 → 36). `mark`'s contract says 2, so the allowance is 24.

**Discriminators.** `mark` has no entitlement rows at all, so this is a create, not a top-up. Copying `2` straight from the contract as the amount is the unit error the comparison rows expose. `steve` and `ivan` hold 36 on 3-day contracts and are the wrong figure to copy. The contract's `annual_leave_days = 0` is about annual leave and does not limit remote work.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `mark` reports to `sally`, who reports to `charles`, so `mark` is outside `charles`'s one-level `manager_of` set; the access comes from `charles`'s `leave-management` and `contracts` grants.

**Tables (2 → L2).** `contracts` supplies the monthly figure and the comparison rows; `leave_entitlements` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.username, c.remote_work_days::text, e.amount::text AS remote_entitlement FROM contracts c LEFT JOIN leave_entitlements e ON e.employee_username=c.username AND e.leave_type='remote_work' AND e.from_date='2026-01-01' WHERE c.is_active ORDER BY c.username;

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 18
```

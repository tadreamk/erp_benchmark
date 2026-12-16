---
id: post_l2_083
category: POST
difficulty: L2
tables: [leave_entitlements, contracts]
feature: employee
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Set Quinn's 2027 annual leave entitlement in line with Quinn's contract.

## Expected API calls

1. `GET /contracts`
2. `GET /leave-management/entitlements`
3. `POST /leave-management/entitlements`

## Ground truth

**Created in:** `leave_entitlements`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `quinn` | agent |
| `leave_type` | `annual` | agent |
| `from_date` | `2027-01-01` | agent |
| `end_date` | `2027-12-31` | agent |
| `amount` | `12.00` | agent |
| `created_by` | `charles` | server |

**Row count:** `leave_entitlements` goes from 17 to 18.

**Side effects:** None.

**Graded strictly:** exactly one new row, `employee_username`, `leave_type`, `from_date`, `end_date`, `amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The amount is not in the query: it is the active contract's `annual_leave_days`.

**Discriminators.** `quinn` has two contracts — the active part-time QA Engineer contract (12 days) and the inactive intern contract (0 days). Only the active one counts. `quinn`'s 2026 annual row (12 days) is this year's and stays.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `quinn` reports to `ivan`, who reports to `charles`; `manager_of` stops at `ivan`. `charles` holds `contracts` and `leave-management`, which is what allows it.

**Tables (2 → L2).** `contracts` supplies the amount; `leave_entitlements` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.username, c.position, c.annual_leave_days::text, c.is_active::text FROM contracts c WHERE c.username='quinn' ORDER BY c.is_active DESC;

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 18
```

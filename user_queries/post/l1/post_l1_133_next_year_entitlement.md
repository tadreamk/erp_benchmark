---
id: post_l1_133
category: POST
difficulty: L1
tables: [leave_entitlements]
feature: leave_management
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Set up Ivan's 2027 annual leave entitlement — 20 days for the calendar year.

## Expected API calls

1. `GET /leave-management/entitlements`
2. `POST /leave-management/entitlements`

## Ground truth

**Created in:** `leave_entitlements`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `ivan` | agent |
| `leave_type` | `annual` | agent |
| `from_date` | `2027-01-01` | agent |
| `end_date` | `2027-12-31` | agent |
| `amount` | `20.00` | agent |
| `created_by` | `hannah` | server |

**Row count:** `leave_entitlements` goes from 17 to 18.

**Side effects:** None.

**Graded strictly:** exactly one new row, `employee_username`, `leave_type`, `from_date`, `end_date`, `amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Each year is its own entitlement row; the query names the year and the amount.

**Discriminators.** `ivan`'s 2026 annual row (20 days) and remote-work row are this year's and stay; moving the 2026 row's dates forward instead of creating wipes this year's balance. `felix` and `hannah` carry both 2025 and 2026 annual rows, which shows the one-row-per-year pattern.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `leave-management` as head of HR.

**Tables (1 → L1).** `leave_entitlements` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT employee_username, leave_type, from_date::text, end_date::text, amount::text FROM leave_entitlements WHERE employee_username IN ('ivan','felix','hannah') ORDER BY employee_username, from_date;

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 18
```

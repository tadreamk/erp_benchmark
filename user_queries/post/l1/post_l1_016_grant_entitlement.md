---
id: post_l1_016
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

Mark has converted to a permanent contract — give Mark the standard 15 days annual leave for 2026.

## Expected API calls

1. `GET /leave-management/entitlements`
2. `POST /leave-management/entitlements`

## Ground truth

**Created in:** `leave_entitlements`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | agent |
| `leave_type` | `annual` | agent |
| `from_date` | `2026-01-01` | agent |
| `end_date` | `2026-12-31` | agent |
| `amount` | `15.00` | agent |
| `notes` | optional; may be null | agent |
| `created_by` | `hannah` | server |

**Row count:** `leave_entitlements` goes from 17 to 18.

**Side effects:** None. Leave already taken is not retrospectively deducted.

**Graded strictly:** exactly one new row, `employee_username`, `leave_type`, `from_date`, `end_date`, `amount`, `notes`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Standard 15 days" and the 2026 window are both confirmed by the GET, which shows the shape every other annual entitlement uses.

**Discriminators.** `mark` currently has **no** entitlement rows at all — the hourly contractor was never given one — so the GET returns nothing for that username. That absence is the signal to create, not an error. `quinn` holds 12 days as a part-timer, which is the near-miss for "standard"; `steve`'s 15 days is the row that matches it. Two closed 2025 windows exist (`felix` and `hannah`) and must not be used as the template.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `head_of_hr` and `leave-management`. `mark` could read the entitlement once created but never grant one.

**Tables (1 → L1).** `leave_entitlements` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT employee_username, leave_type, amount::text, from_date::text, end_date::text FROM leave_entitlements WHERE leave_type='annual' ORDER BY employee_username;

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 18
```

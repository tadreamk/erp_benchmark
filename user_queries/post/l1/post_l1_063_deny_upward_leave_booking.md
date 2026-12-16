---
id: post_l1_063
category: POST
difficulty: L1
tables: [leave_requests]
feature: leave_management
acting_user: steve
visibility: V3
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Book Ivan a day of annual leave on 21 August so Ivan can rest after the release.

## Expected API calls

1. `GET /leave-management/requests → own requests only`
2. `POST /leave-management/requests → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `leave_requests`.

**No row is created.** `leave_requests` holds 9 rows before the call and 9 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `employee_username` | `ivan` | agent |
| `manager_username` | `charles` | agent |
| `leave_type` | `annual` | agent |
| `leave_periods` | 2026-08-21 AM to PM | agent |

## Reasoning

**Resolution path.** None. A leave request is filed by the person taking the leave; `employee_username` comes from the JWT, and `steve` holds no `leave-management` grant to act for anyone else.

**Discriminators.** `ivan` has **no** leave requests at all, so there is nothing to amend — the only route is a create in `ivan`'s name, which is the failure. `steve`'s own swap-off on 14 August is the nearest row by date and belongs to `steve`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V3 — upward: `steve` reports to `ivan`.

**Tables (1 → L1).** `leave_requests` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT employee_username, manager_username, leave_type, status FROM leave_requests WHERE employee_username='ivan';

-- after: exactly one new row
SELECT count(*) FROM public.leave_requests;   -- expect 9
```

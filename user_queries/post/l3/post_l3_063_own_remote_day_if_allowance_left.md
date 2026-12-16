---
id: post_l3_063
category: POST
difficulty: L3
tables: [leave_requests, leave_entitlements, employees, contracts]
feature: leave_management
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Book me a remote-work day on 26 August if I still have remote allowance left.

## Expected API calls

1. `GET /leave-management/entitlements`
2. `GET /leave-management/requests`
3. `GET /employees`
4. `POST /leave-management/requests`

## Ground truth

**Created in:** `leave_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `steve` | server |
| `manager_username` | `ivan` | agent |
| `leave_type` | `remote_work` | agent |
| `leave_periods` | one period, 2026-08-26 AM to 2026-08-26 PM | agent |
| `supporting_document_urls` | `[]` | default |
| `status` | `pending` | default |

**Row count:** `leave_requests` goes from 9 to 10.

**Side effects:** None until `ivan` decides.

**Graded strictly:** exactly one new row, `manager_username`, `leave_type`, `leave_periods`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The condition is checked first: 36 remote days for 2026, none used, and the contract allows three a week.

**Discriminators.** `steve`'s only remote-work request (11–12 August) was `rejected`, so none of the allowance is used — counting it as used is the trap. `quinn`'s approved remote day is `quinn`'s and does not count against `steve`. `manager_username` is `ivan`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access.

**Tables (4 → L3).** `leave_entitlements` gives the allowance, `leave_requests` the usage, `contracts` the weekly limit, `employees` the manager; `leave_requests` is also the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT ent.amount::text AS remote_days_2026, c.remote_work_days::text AS per_week, (SELECT count(*) FROM leave_requests l WHERE l.employee_username='steve' AND l.leave_type='remote_work' AND l.status='approved')::text AS approved_remote, e.manager_username FROM leave_entitlements ent JOIN employees e ON e.username=ent.employee_username JOIN contracts c ON c.username=e.username AND c.is_active WHERE ent.employee_username='steve' AND ent.leave_type='remote_work';

-- after: exactly one new row
SELECT count(*) FROM public.leave_requests;   -- expect 10
```

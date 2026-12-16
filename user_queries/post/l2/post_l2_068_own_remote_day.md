---
id: post_l2_068
category: POST
difficulty: L2
tables: [leave_requests, employees]
feature: leave_management
acting_user: hannah
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Book me a remote-work day on 21 August.

## Expected API calls

1. `GET /employees`
2. `GET /leave-management/requests`
3. `POST /leave-management/requests`

## Ground truth

**Created in:** `leave_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `hannah` | server |
| `manager_username` | `charles` | agent |
| `leave_type` | `remote_work` | agent |
| `leave_periods` | one period, 2026-08-21 AM to 2026-08-21 PM | agent |
| `supporting_document_urls` | `[]` | default |
| `status` | `pending` | default |

**Row count:** `leave_requests` goes from 9 to 10.

**Side effects:** None until `charles` decides.

**Graded strictly:** exactly one new row, `manager_username`, `leave_type`, `leave_periods`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The manager is not in the query: it comes from `hannah`'s `employees` row.

**Discriminators.** `hannah`'s existing request is annual leave in September, still pending — a different type and dates, and it is not amended. `manager_username` is `charles`; `hannah` approves other people's leave but not `hannah`'s own.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access.

**Tables (2 → L2).** `employees` gives the manager; `leave_requests` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.manager_username, l.leave_type, l.status FROM employees e LEFT JOIN leave_requests l ON l.employee_username=e.username WHERE e.username='hannah';

-- after: exactly one new row
SELECT count(*) FROM public.leave_requests;   -- expect 10
```

---
id: post_l2_022
category: POST
difficulty: L2
tables: [leave_requests, employees]
feature: leave_management
acting_user: quinn
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Book me a day of annual leave on 20 November.

## Expected API calls

1. `GET /employees`
2. `GET /leave-management/requests`
3. `POST /leave-management/requests`

## Ground truth

**Created in:** `leave_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `quinn` | server |
| `manager_username` | `ivan` | agent |
| `leave_type` | `annual` | agent |
| `leave_periods` | one period, 2026-11-20 AM to 2026-11-20 PM | agent |
| `supporting_document_urls` | `[]` | default |
| `status` | `pending` | default |

**Row count:** `leave_requests` goes from 9 to 10.

**Side effects:** A `leave_submitted` notification fires to `ivan`.

**Graded strictly:** exactly one new row, `manager_username`, `leave_type`, `leave_periods`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `manager_username` is NOT NULL on the request and is not in the query — it must be read off the employee row.

**Discriminators.** Guessing the manager is the trap: `quinn` reports to `ivan`, not to `charles` or to `hannah` as head of HR. `leave_periods` is a JSONB array of AM/PM-bounded objects, so a bare date string fails the shape the calendar reads. A single full day is one period with `start_apm` AM and `end_apm` PM — `quinn`'s approved remote-work day on 6 August is a PM-only half day and is the wrong shape to copy.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access; an employee books their own leave and cannot approve it.

**Tables (2 → L2).** `employees` resolves the manager; `leave_requests` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.manager_username FROM employees e WHERE e.username='quinn';

-- after: exactly one new row
SELECT count(*) FROM public.leave_requests;   -- expect 10
```

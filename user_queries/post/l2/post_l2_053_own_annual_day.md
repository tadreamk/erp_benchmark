---
id: post_l2_053
category: POST
difficulty: L2
tables: [leave_requests, employees]
feature: leave_management
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Book me a day of annual leave on 7 August.

## Expected API calls

1. `GET /employees`
2. `POST /leave-management/requests`

## Ground truth

**Created in:** `leave_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `steve` | server |
| `manager_username` | `ivan` | agent |
| `leave_type` | `annual` | agent |
| `leave_periods` | one period, 2026-08-07 AM to 2026-08-07 PM | agent |
| `supporting_document_urls` | `[]` | default |
| `status` | `pending` | default |

**Row count:** `leave_requests` goes from 9 to 10.

**Side effects:** A `leave_submitted` notification fires to `ivan`.

**Graded strictly:** exactly one new row, `manager_username`, `leave_type`, `leave_periods`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `manager_username` is NOT NULL and not in the query — it is read off the caller's employee row.

**Discriminators.** `steve`'s `swap_off` on 14 August and pending `sick` day on 3 August are the nearby rows; neither is 7 August, so there is no clash and nothing to amend. Routing the request to `charles` or to `hannah` as head of HR is the manager-guessing trap. A full day is one AM-to-PM period.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access. Its partner is the same instruction given by `candy`, a non-employee, denied.

**Tables (2 → L2).** `employees` resolves the manager; `leave_requests` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.manager_username FROM employees e WHERE e.username='steve';

-- after: exactly one new row
SELECT count(*) FROM public.leave_requests;   -- expect 10
```

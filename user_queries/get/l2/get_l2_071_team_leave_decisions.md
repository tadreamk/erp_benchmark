---
id: get_l2_071
category: GET
difficulty: L2
tables: [leave_requests, employees]
feature: leave_management
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Has anyone on my team asked for leave, and what happened to it?

## Expected API calls

1. `GET /employees`
2. `GET /leave-management/requests`

## Ground truth

1 row(s). Ordered by `created_at`.

| leave_type | status |
|---|---|
| no_pay | rejected |

## Reasoning

**Resolution path.** The team is `sally`'s direct reports in `employees`; their requests are in `leave_requests`.

**Discriminators.** `mark`'s one `no_pay` request was rejected by `sally` herself. `sally`'s own maternity request is not "my team's". The other seven requests belong to people outside the team.

**Visibility.** V4 — downward visibility over a direct report's leave.

**Tables (2 → L2).** `employees` gives the team; `leave_requests` gives the requests.

## Verification SQL

```sql
SELECT l.leave_type, l.status FROM leave_requests l JOIN employees e ON e.username=l.employee_username WHERE e.manager_username='sally' ORDER BY l.created_at;
```

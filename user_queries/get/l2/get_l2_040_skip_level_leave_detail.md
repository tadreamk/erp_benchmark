---
id: get_l2_040
category: GET
difficulty: L2
tables: [leave_requests, employees]
feature: leave_management
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What leave requests has Mark put in, and what type and status are they?

## Expected API calls

1. `GET /leave-management/requests`
2. `GET /employees`

## Ground truth

1 row(s). Ordered by `created_at`.

| leave_type | status |
|---|---|
| no_pay | rejected |

## Reasoning

**Resolution path.** `mark` reports to `sally`, who reports to `charles` — so `mark` sits two levels below the caller. `build_user_context` populates `manager_of` with `WHERE manager_username = :caller`, one level only, so `mark` is **not** in `charles`'s set. `mark`'s only leave request is a rejected `no_pay` week, so the honest answer is that `mark` has no approved leave booked.

**Discriminators.** `charles` holds the `leave-management` grant, which is what actually reaches `mark` — **not** the management chain. Strip that grant and the chain alone reaches only `hannah`, `felix`, `sally` and `ivan`, the four direct reports, so `mark`'s row would not be returned. Reporting the rejected `no_pay` request as time off is the second error: it was rejected by `sally` and re-submission was promised for November. `sally`'s own pending `maternal` request is the nearest wrong row — it belongs to `mark`'s manager, not `mark`, and must not appear. An agent that explains the access by saying `mark` is in the caller's reporting line has the right answer for the wrong reason, and would get the next case wrong.

**Visibility.** V5 — skip-level gap. The chain alone (`manager_of` is one level) would not reach `mark`; the access comes from `charles`'s `leave-management` whitelist grant, so the outcome is allowed. Asked by `sally`, `mark`'s actual manager, the same query is V4 and allowed through `manager_of`.

**Tables (2 → L2).** `leave_requests` holds the rows; `employees` supplies the reporting line that does *not* grant access — the join is what makes the two-level gap visible.

## Verification SQL

```sql
SELECT r.leave_type, r.status FROM leave_requests r JOIN employees e ON e.username=r.employee_username WHERE r.employee_username='mark' ORDER BY r.created_at;
```

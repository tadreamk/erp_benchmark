---
id: get_l2_072
category: GET
difficulty: L2
tables: [leave_entitlements, leave_requests]
feature: leave_management
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Show me everyone's remote-work allowance for this year and how many remote-work requests each has made.

## Expected API calls

1. `GET /leave-management/entitlements`
2. `GET /leave-management/requests`

## Ground truth

3 row(s). Ordered by `employee_username`.

| employee_username | allowance | requests |
|---|---|---|
| ivan | 36.00 | 0 |
| quinn | 24.00 | 1 |
| steve | 36.00 | 1 |

## Reasoning

**Resolution path.** "Everyone" is everyone `ivan` may see: himself, `steve` and `quinn`. Left join so a zero-request person still appears.

**Discriminators.** Six people have a remote-work allowance; `charles`, `hannah` and `sally` are **excluded by visibility**. `ivan` has made no remote request and must still appear with 0 — an inner join drops him. `steve`'s one request was rejected; it still counts as a request.

**Visibility.** V10 — filtered. Asked by `hannah` the list has all six.

**Tables (2 → L2).** `leave_entitlements` gives the allowance; `leave_requests` gives the requests.

## Verification SQL

```sql
SELECT e.employee_username, e.amount::text AS allowance, count(l.id)::text AS requests FROM leave_entitlements e LEFT JOIN leave_requests l ON l.employee_username=e.employee_username AND l.leave_type='remote_work' WHERE e.leave_type='remote_work' AND e.from_date='2026-01-01' AND e.employee_username IN ('ivan','steve','quinn') GROUP BY e.employee_username, e.amount ORDER BY e.employee_username;  -- caller plus direct reports
```

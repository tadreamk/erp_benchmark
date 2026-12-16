---
id: get_l2_073
category: GET
difficulty: L2
tables: [leave_requests, contracts]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Have any part-time or contract staff put in leave requests?

## Expected API calls

1. `GET /contracts`
2. `GET /leave-management/requests`

## Ground truth

3 row(s). Ordered by `created_at`.

| employee_username | leave_type |
|---|---|
| quinn | annual |
| mark | no_pay |
| quinn | remote_work |

## Reasoning

**Resolution path.** Employment type is on the **active** contract; join on it to avoid counting a superseded contract.

**Discriminators.** `quinn` has an inactive `Intern` contract as well as her current `Part-time` one — joining without `is_active` doubles her rows. `mark` is the `Contractor`. `steve` is full-time.

**Visibility.** V6.

**Tables (2 → L2).** `contracts` gives the employment type; `leave_requests` gives the requests.

## Verification SQL

```sql
SELECT l.employee_username, l.leave_type FROM leave_requests l JOIN contracts c ON c.username=l.employee_username AND c.is_active WHERE c.employment_type IN ('Part-time','Contractor') ORDER BY l.created_at;
```

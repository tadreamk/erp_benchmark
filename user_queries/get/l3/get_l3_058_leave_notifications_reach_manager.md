---
id: get_l3_058
category: GET
difficulty: L3
tables: [notifications, leave_requests, notification_recipients, employees]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each leave-request notification, did it reach the requester's manager?

## Expected API calls

1. `GET /notification-settings/notifications`
2. `GET /leave-management/requests`
3. `GET /employees`

## Ground truth

3 row(s). Ordered by notification date.

| employee_username | reached_manager |
|---|---|
| hannah | true |
| sally | true |
| steve | true |

## Reasoning

**Resolution path.** Notification → the leave request it points at (manager) → its recipients → compare.

**Discriminators.** All three leave notifications reached the right manager: `hannah`'s and `sally`'s went to `charles`, `steve`'s to `ivan`. The answer is "yes" for every row. Six leave requests have no notification at all — they are not in scope, and an agent that starts from leave requests reports them as failures.

**Visibility.** V6.

**Tables (4 → L3).** `notifications` and `notification_recipients` give who was told, `leave_requests` the manager, `employees` the requester.

## Verification SQL

```sql
SELECT l.employee_username, (nr.username = l.manager_username)::text AS reached_manager FROM notifications n JOIN leave_requests l ON l.id=n.entity_id AND n.entity_type='leave_request' JOIN notification_recipients nr ON nr.notification_id=n.id JOIN employees e ON e.username=l.employee_username ORDER BY n.created_at;
```

---
id: get_l3_064
category: GET
difficulty: L3
tables: [notifications, onboarding_workflows, notification_recipients, employees]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which notifications have gone out about onboardings — about whom, and to whom?

## Expected API calls

1. `GET /notification-settings/notifications`
2. `GET /onboarding`
3. `GET /employees`

## Ground truth

2 row(s). Ordered by notification date.

| talent_username | title | recipient |
|---|---|---|
| bruno | Onboarding cancelled | charles |
| doris | Onboarding confirmed | hannah |

## Reasoning

**Resolution path.** Notification → the onboarding it points at (the talent) → recipients → their names.

**Discriminators.** Two onboarding notifications exist: `bruno`'s cancellation went to `charles`, `doris`'s CEO confirmation went to `hannah`. The five live onboardings have generated no notification — absent, not missing data. The recruitment notifications are about the same people but hang off `job_application_workflow`.

**Visibility.** V6.

**Tables (4 → L3).** `notifications`, `onboarding_workflows`, `notification_recipients` and `employees`.

## Verification SQL

```sql
SELECT o.talent_username, n.title, nr.username AS recipient FROM notifications n JOIN onboarding_workflows o ON o.id=n.entity_id AND n.entity_type='onboarding_workflow' JOIN notification_recipients nr ON nr.notification_id=n.id JOIN employees e ON e.username=nr.username ORDER BY n.created_at;
```

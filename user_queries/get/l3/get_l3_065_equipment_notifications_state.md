---
id: get_l3_065
category: GET
difficulty: L3
tables: [notifications, equipment_management, notification_recipients, employees]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which equipment notifications went out, for which item, and did the recipient read or dismiss them?

## Expected API calls

1. `GET /notification-settings/notifications`
2. `GET /equipment-management`
3. `GET /employees`

## Ground truth

2 row(s). Ordered by notification date.

| description | title | recipient | is_read | is_dismissed |
|---|---|---|---|---|
| MacBook Pro 14" M4, 32GB / 1TB — engineering standard build | Equipment assigned | steve | true | true |
| Analytics platform — annual site licence | Licence renewal due | felix | false | true |

## Reasoning

**Resolution path.** Notification → the equipment row → recipient state → recipient.

**Discriminators.** Both equipment notifications were dismissed: `steve` read his MacBook assignment first, `felix` dismissed the licence renewal unread. The licence is assigned to `ivan`, yet the renewal reminder went to `felix` — the holder and the recipient differ, and an agent that assumes they match names the wrong person.

**Visibility.** V6.

**Tables (4 → L3).** `notifications`, `equipment_management`, `notification_recipients` and `employees`.

## Verification SQL

```sql
SELECT m.description, n.title, nr.username AS recipient, nr.is_read::text, nr.is_dismissed::text FROM notifications n JOIN equipment_management m ON m.id=n.entity_id AND n.entity_type='equipment' JOIN notification_recipients nr ON nr.notification_id=n.id JOIN employees e ON e.username=nr.username ORDER BY n.created_at;
```

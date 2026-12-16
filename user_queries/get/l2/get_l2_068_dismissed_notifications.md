---
id: get_l2_068
category: GET
difficulty: L2
tables: [notifications, notification_recipients]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which notifications has someone dismissed, and were they read first?

## Expected API calls

1. `GET /notification-settings/notifications`

## Ground truth

2 row(s). Ordered by notification `created_at`.

| title | username | is_read |
|---|---|---|
| Equipment assigned | steve | true |
| Licence renewal due | felix | false |

## Reasoning

**Resolution path.** Dismissal is per recipient; the title is on the notification.

**Discriminators.** Two recipient rows are dismissed: `steve` read his equipment notification first, `felix` dismissed the licence-renewal reminder unread. `quinn`'s 18 unread rows are not dismissed — ignored is not dismissed.

**Visibility.** V6.

**Tables (2 → L2).** `notification_recipients` holds the dismissal; `notifications` holds the title.

## Verification SQL

```sql
SELECT n.title, r.username, r.is_read::text FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id WHERE r.is_dismissed ORDER BY n.created_at;
```

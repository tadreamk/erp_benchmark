---
id: get_l1_103
category: GET
difficulty: L1
tables: [notification_recipients]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who has unread notifications, and how many each?

## Expected API calls

1. `GET /notification-settings/notifications`

## Ground truth

5 row(s). Ordered by count desc, then `username`.

| username | unread |
|---|---|
| quinn | 18 |
| ivan | 2 |
| charles | 1 |
| felix | 1 |
| hannah | 1 |

## Reasoning

**Resolution path.** Group the unread recipient rows by user.

**Discriminators.** `felix`'s one unread row is also dismissed — it is still unread, so it counts. `steve`'s dismissed row was read and does not. `quinn`'s 18 all come from the bulk mention tail.

**Visibility.** V6.

**Tables (1 → L1).** `notification_recipients` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username, count(*)::text AS unread FROM notification_recipients WHERE NOT is_read GROUP BY username ORDER BY count(*) DESC, username;
```

---
id: get_l1_102
category: GET
difficulty: L1
tables: [notification_recipients]
feature: notification
acting_user: felix
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many of my notifications did I dismiss without ever reading?

## Expected API calls

1. `GET /notification-settings/notifications (scoped to the caller)`

## Ground truth

1 row(s). Single aggregate row.

| dismissed_unread |
|---|
| 1 |

## Reasoning

**Resolution path.** Both flags at once: `is_dismissed` true and `is_read` false.

**Discriminators.** `felix`'s licence-renewal notification is dismissed and unread. `steve` also dismissed one, but he read it first and it is his, not `felix`'s.

**Visibility.** V1 — self-access.

**Tables (1 → L1).** `notification_recipients` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT count(*)::text AS dismissed_unread FROM notification_recipients WHERE username='felix' AND is_dismissed AND NOT is_read;
```

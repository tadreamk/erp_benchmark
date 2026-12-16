---
id: get_l2_012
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

Which notifications went to more than one person?

## Expected API calls

1. `GET /notification-settings/notifications`

## Ground truth

1 row(s). Ordered by recipient count desc, then `title`.

| title |
|---|
| New job application |

## Reasoning

**Resolution path.** Fan-out lives entirely in the child table; the notification row itself says nothing about who received it.

**Discriminators.** Eighteen bulk comment-mention notifications all went to `quinn` alone — they make up more than half the notification count but never the fan-out, so an agent reasoning from `notifications` alone sees volume that is not reach. Grouping by title rather than by notification makes the same mistake in SQL: the eighteen single-recipient `You were mentioned in a comment` rows collapse into one apparent eighteen-person broadcast, and the three separate `Leave request submitted` notices (to `charles`, `ivan`, `charles`) look like one three-person notice. Only `New job application` genuinely reached two people, `hannah` and `ivan`.

**Visibility.** V6 — the CEO sees the whole notification log. A non-admin caller sees only their own recipient rows.

**Tables (2 → L2).** `notifications` supplies the titles; `notification_recipients` supplies the fan-out counts.

## Verification SQL

```sql
SELECT n.title FROM notifications n JOIN notification_recipients r ON r.notification_id=n.id GROUP BY n.id, n.title HAVING count(r.id) > 1 ORDER BY count(r.id) DESC, n.title;
```

---
id: put_l3_028
category: PUT
difficulty: L3
tables: [tasks, comments, notifications, notification_recipients]
feature: notification
acting_user: quinn
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The dashboard task thread has buried my notifications — dismiss everything it generated for me.

## Expected API calls

1. `GET /tasks`
2. `GET /comment-thread`
3. `GET /notification-settings/notifications`
4. `PUT /notification-settings/notifications/{id}/dismiss`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_dismissed` | `_(not selected)_` | **`true`** |
| `rows_to_dismiss` | `18` | unchanged |

**Side effects:** Eighteen recipient rows move to `is_dismissed = true`; `is_read` stays false on all of them.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** The notifications point at the task through `entity_type` plus `entity_id`; the recipient rows are the caller's own.

**Discriminators.** Eighteen notifications came from that one task and all eighteen recipient rows are `quinn`'s — every undismissed row `quinn` holds. Dismissing the **notification** rather than `quinn`'s recipient rows is not a per-user action and is not what was asked. The task also carries a soft-deleted comment, which must not be counted as thread activity.

**Field derivation.** `is_dismissed` → `true`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access; recipient rows are per-user.

**Tables (4 → L3).** `tasks` identifies the thread, `comments` the discussion context, `notifications` the messages, `notification_recipients` the rows written.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT count(r.id)::text AS rows_to_dismiss FROM notifications n JOIN notification_recipients r ON r.notification_id=n.id JOIN tasks t ON t.id=n.entity_id AND n.entity_type='task' LEFT JOIN comments c ON c.entity_id=t.id AND c.entity_type='task' WHERE r.username='quinn' AND NOT r.is_dismissed AND t.title ILIKE '%customer dashboard%' GROUP BY r.username;
```

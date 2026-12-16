---
id: put_l2_015
category: PUT
difficulty: L2
tables: [notifications, notification_recipients]
feature: notification
acting_user: quinn
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

That one task thread has flooded my notifications — dismiss everything it sent me.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `PUT /notification-settings/notifications/{id}/dismiss`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_dismissed` | `_(not selected)_` | **`true`** |
| `username` | `quinn` | unchanged |
| `rows_to_dismiss` | `18` | unchanged |

**Side effects:** Eighteen recipient rows move to `is_dismissed = true`. `is_read` stays false on all of them — dismissing is not reading.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** The flood is the eighteen `comment_mention` notifications on one task; the write applies to `quinn`'s recipient rows for those, not to the notifications themselves.

**Discriminators.** Dismissing the **notification** rather than the recipient row is not a per-user action and is not what was asked. Every one of `quinn`'s recipient rows comes from this thread, and the same notifications went to nobody else. `steve`'s equipment alert and `felix`'s licence-renewal alert are the only rows already dismissed; touching either would clear another person's list.

**Field derivation.** `is_dismissed` → `true`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access; recipient rows are per-user.

**Tables (2 → L2).** `notifications` identifies the flooding thread by type; `notification_recipients` holds the rows actually written.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.username, count(*)::text AS rows_to_dismiss FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id WHERE r.username='quinn' AND n.notification_type='comment_mention' AND NOT r.is_dismissed GROUP BY r.username;
```

---
id: put_l2_078
category: PUT
difficulty: L2
tables: [notification_recipients, notifications]
feature: notification
acting_user: quinn
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Mark the oldest of my dashboard mention alerts as read.

## Expected API calls

1. `GET /notification-settings/notifications (own rows)`
2. `PUT /notification-settings/notifications/{id}/read`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_read` | `false` | **`true`** |
| `read_at` | `NULL` | **`<server clock at call time>`** |
| `username` | `quinn` | unchanged |
| `message` | `You were mentioned in the "Rebuild the customer dashboard" thread (update 1 of 18).` | unchanged |
| `created_at` | `2026-07-21 03:00:00+08` | unchanged |

**Side effects:** None.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** `quinn` has 18 mention alerts on the dashboard thread; the oldest is update 1 of 18, created on 21 July.

**Discriminators.** The other 17 alerts — `update 2 of 18` to `update 18 of 18` — are the same message with a later update number and must stay unread. Reading by the update number works too, but the creation time is the field of record.

**Field derivation.** `is_read` → `true`, `read_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a recipient row belongs to the recipient.

**Tables (2 → L2).** `notifications` carries the creation time; `notification_recipients` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.username, n.message, n.created_at::text, r.is_read::text, coalesce(r.read_at::text,'NULL') AS read_at FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id WHERE r.username='quinn' AND n.created_at=(SELECT min(n2.created_at) FROM notifications n2 JOIN notification_recipients r2 ON r2.notification_id=n2.id WHERE r2.username='quinn');
```

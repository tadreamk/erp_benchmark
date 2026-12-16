---
id: post_l2_044
category: POST
difficulty: L2
tables: [notification_recipients, notifications]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Make sure HR also receives the notice about Sally's maternity leave request.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `POST /notification-settings/notifications/{id}/recipients`

## Ground truth

**Created in:** `notification_recipients`

| Column | Value | Source |
|---|---|---|
| `notification_id` | the notification about sally's maternity leave request | agent |
| `username` | `hannah` | agent |
| `is_read` | `false` | default |
| `is_dismissed` | `false` | default |

**Row count:** `notification_recipients` goes from 31 to 32.

**Side effects:** `hannah`'s unread count rises by one.

**Graded strictly:** exactly one new row, `notification_id`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Recipients are separate rows keyed to a notification; the notification must be resolved first. Three `leave_submitted` notifications share one title, so only the message tells them apart — the one naming `sally`'s maternity leave is the target. HR in this org is one person, `hannah`.

**Discriminators.** `hannah`'s own annual-leave notification for 14-18 September is the near-miss: it is about `hannah`, and adding `hannah` as its recipient sends `hannah` a notice of `hannah`'s own request. The target notification already reaches `charles`, so the new row is an addition for `hannah`, not a replacement. `notification_id` has an FK, so an invented id fails rather than misdelivering.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `notification-settings`, the grant that reaches the notification routes.

**Tables (2 → L2).** `notifications` resolves the notification id from its message; `notification_recipients` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT n.id::text, n.title, n.message, string_agg(r.username, ',') AS recipients FROM notifications n LEFT JOIN notification_recipients r ON r.notification_id=n.id WHERE n.entity_type='leave_request' GROUP BY n.id, n.title, n.message ORDER BY n.created_at;

-- after: exactly one new row
SELECT count(*) FROM public.notification_recipients;   -- expect 32
```

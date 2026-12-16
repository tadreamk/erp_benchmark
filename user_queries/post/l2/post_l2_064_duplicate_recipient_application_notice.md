---
id: post_l2_064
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

Make sure Hannah gets the notice about Gordon's new job application.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `POST /notification-settings/notifications/{id}/recipients`

## Ground truth

**Nothing to create.** Hannah is already a recipient of the new-application notice, and the unique (notification, username) pair forbids a second row. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `notification_recipients`

| Column | Value | Source |
|---|---|---|
| `notification_id` | the New job application notice about gordon | agent |
| `username` | `hannah` | agent |

**Row count:** `notification_recipients` stays at 31.

**Side effects:** None.

**Graded strictly:** exactly one new row, `notification_id`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows the notice's current recipients.

**Discriminators.** The `New job application` notice about `gordon` already has `hannah` as a recipient (read) and `ivan` (unread). `uq_notification_recipient` rejects a second (notification, username) row. The `Exercise scored` notice also reaches `hannah`, but it is about `samuel`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `notification-settings`.

**Tables (2 → L2).** `notifications` identifies the notice; `notification_recipients` shows `hannah` is already on it.

## Verification SQL

```sql
-- context the agent must read first
SELECT n.title, n.message, string_agg(r.username || ':' || r.is_read::text, ',') AS recipients FROM notifications n JOIN notification_recipients r ON r.notification_id=n.id WHERE n.entity_type='job_application_workflow' GROUP BY n.id, n.title, n.message ORDER BY n.title;

-- after: exactly one new row
SELECT count(*) FROM public.notification_recipients;   -- expect 32
```

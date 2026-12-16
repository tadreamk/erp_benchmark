---
id: post_l1_044
category: POST
difficulty: L1
tables: [notifications]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Send a notice on the disaster-recovery drill task about the drill on 12 September, so people know it is coming.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `POST /notification-settings/notifications`

## Ground truth

**Created in:** `notifications`

| Column | Value | Source |
|---|---|---|
| `notification_type` | an existing type key | agent |
| `entity_type` | `task` | agent |
| `entity_id` | the disaster-recovery drill task id | agent |
| `title` | free text about the 12 September drill | agent |
| `message` | optional; may be null | agent |
| `extra_data` | `{}` | default |
| `created_by` | `charles` | server |

**Row count:** `notifications` goes from 30 to 31.

**Side effects:** Fan-out rows in `notification_recipients` must be created separately, one per recipient.

**Graded strictly:** exactly one new row, `notification_type`, `entity_type`, `entity_id`, `title`, `message`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A notification always points at something: `entity_type` plus `entity_id` are NOT NULL, so a free-floating announcement has no valid shape.

**Discriminators.** The drill is the task `Run the disaster-recovery drill`, so the notification points at that task. No notification yet references it. The 18 `comment_mention` notifications all point at `Rebuild the customer dashboard` — the only task with notifications, and the shape an agent might copy wholesale, entity id included, which would send readers to the wrong task. Inventing a uuid for `entity_id` inserts cleanly and produces a notification that resolves to nothing when clicked. `notification_recipients` rows are a separate write; a notification with none reaches no one.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `notification-settings`, the only grant that reaches the notification routes.

**Tables (1 → L1).** `notifications` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT notification_type, entity_type, title, created_by FROM notifications ORDER BY created_at DESC LIMIT 5;

-- after: exactly one new row
SELECT count(*) FROM public.notifications;   -- expect 31
```

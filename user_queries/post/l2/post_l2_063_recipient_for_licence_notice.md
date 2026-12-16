---
id: post_l2_063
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

Add Felix as a recipient of the analytics licence approval notice.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `POST /notification-settings/notifications/{id}/recipients`

## Ground truth

**Created in:** `notification_recipients`

| Column | Value | Source |
|---|---|---|
| `notification_id` | the Expense awaiting approval notice about the analytics platform licence | agent |
| `username` | `felix` | agent |
| `is_read` | `false` | default |
| `is_dismissed` | `false` | default |

**Row count:** `notification_recipients` goes from 31 to 32.

**Side effects:** None.

**Graded strictly:** exactly one new row, `notification_id`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The notice is found through its message, then a recipient row is added for it.

**Discriminators.** Two expense notices exist: `Expense awaiting approval` (the licence, recipient `charles`) and `Expense approved` (the server refresh, recipient `ivan`). Only the first is the approval notice. `felix` filed the licence expense but is not yet a recipient.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `notification-settings`.

**Tables (2 → L2).** `notifications` identifies the notice; `notification_recipients` is the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT n.title, n.message, string_agg(r.username, ',') AS recipients FROM notifications n LEFT JOIN notification_recipients r ON r.notification_id=n.id WHERE n.entity_type='expense' GROUP BY n.id, n.title, n.message ORDER BY n.title;

-- after: exactly one new row
SELECT count(*) FROM public.notification_recipients;   -- expect 32
```

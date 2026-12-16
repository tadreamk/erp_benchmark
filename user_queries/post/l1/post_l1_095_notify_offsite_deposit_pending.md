---
id: post_l1_095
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

Raise a notification that the team offsite venue deposit is waiting for approval.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `POST /notification-settings/notifications`

## Ground truth

**Created in:** `notifications`

| Column | Value | Source |
|---|---|---|
| `notification_type` | `expense_pending_approval` | agent |
| `entity_type` | `expense` | agent |
| `entity_id` | the Team offsite venue deposit expense id | agent |
| `title` | free text saying an expense awaits approval | agent |
| `message` | optional; may be null | agent |
| `extra_data` | `{}` | default |
| `created_by` | `charles` | server |

**Row count:** `notifications` goes from 30 to 31.

**Side effects:** None. Recipients are a separate write.

**Graded strictly:** exactly one new row, `notification_type`, `entity_type`, `entity_id`, `title`, `message`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `expense_pending_approval` is the existing type key for exactly this event; only the entity differs.

**Discriminators.** The existing `expense_pending_approval` notice points at the `Annual analytics platform licence`; copying it wholesale, entity id included, sends readers to the wrong expense. `Office stationery — July` is also `pending` but is not the one asked about. `expense_approved` is the wrong type.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `notification-settings`.

**Tables (1 → L1).** `notifications` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT notification_type, entity_type, title, message FROM notifications WHERE entity_type='expense' ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.notifications;   -- expect 31
```

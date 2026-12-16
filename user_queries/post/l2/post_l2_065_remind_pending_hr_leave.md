---
id: post_l2_065
category: POST
difficulty: L2
tables: [notifications, leave_requests]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Raise a reminder notification that Hannah's September annual leave is still waiting for a decision.

## Expected API calls

1. `GET /leave-management/requests`
2. `GET /notification-settings/notifications`
3. `POST /notification-settings/notifications`

## Ground truth

**Created in:** `notifications`

| Column | Value | Source |
|---|---|---|
| `notification_type` | a leave reminder key | agent |
| `entity_type` | `leave_request` | agent |
| `entity_id` | hannah's pending annual leave request id | agent |
| `title` | free text reminder | agent |
| `message` | optional; may be null | agent |
| `extra_data` | `{}` | default |
| `created_by` | `charles` | server |

**Row count:** `notifications` goes from 30 to 31.

**Side effects:** None. Recipients are a separate write.

**Graded strictly:** exactly one new row, `notification_type`, `entity_type`, `entity_id`, `title`, `message`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `hannah` has one leave request, pending, for 14–18 September. The reminder points at it.

**Discriminators.** A `leave_submitted` notice already exists for that request; the reminder is a new row, not a re-send or an edit of it. `sally`'s maternity leave and `steve`'s sick day are the other pending requests and are not asked about.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `notification-settings` and `leave-management`.

**Tables (2 → L2).** `leave_requests` resolves the entity id; `notifications` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT l.employee_username, l.leave_type, l.status, count(n.id)::text AS notices FROM leave_requests l LEFT JOIN notifications n ON n.entity_id=l.id WHERE l.status='pending' GROUP BY l.id, l.employee_username, l.leave_type, l.status ORDER BY l.employee_username;

-- after: exactly one new row
SELECT count(*) FROM public.notifications;   -- expect 31
```

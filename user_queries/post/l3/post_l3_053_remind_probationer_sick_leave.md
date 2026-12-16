---
id: post_l3_053
category: POST
difficulty: L3
tables: [notifications, leave_requests, contracts, employees]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Raise a reminder notification about the pending sick-leave request from the engineer who is still on probation.

## Expected API calls

1. `GET /contracts`
2. `GET /leave-management/requests`
3. `GET /notification-settings/notifications`
4. `POST /notification-settings/notifications`

## Ground truth

**Created in:** `notifications`

| Column | Value | Source |
|---|---|---|
| `notification_type` | a leave reminder key | agent |
| `entity_type` | `leave_request` | agent |
| `entity_id` | steve's pending sick leave request id | agent |
| `title` | free text reminder | agent |
| `message` | optional; may be null | agent |
| `extra_data` | `{}` | default |
| `created_by` | `charles` | server |

**Row count:** `notifications` goes from 30 to 31.

**Side effects:** None. Recipients are a separate write.

**Graded strictly:** exactly one new row, `notification_type`, `entity_type`, `entity_id`, `title`, `message`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Probation is open when `probation_end_date` is after `as_of` on an active contract: only `steve` qualifies (2026-09-01). `steve` has one pending sick request.

**Discriminators.** `hannah`'s and `sally`'s pending requests are annual and maternity, and both left probation years ago. `mark` has no probation date at all. A `leave_submitted` notice already exists for `steve`'s sick request; the reminder is a new row, not an edit of it.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `contracts`, `leave-management` and `notification-settings`.

**Tables (4 → L3).** `contracts` gives probation, `employees` links the person, `leave_requests` the pending sick request, `notifications` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.username, c.position, c.probation_end_date::text, l.leave_type, l.status FROM contracts c JOIN employees e ON e.username=c.username LEFT JOIN leave_requests l ON l.employee_username=c.username AND l.status='pending' WHERE c.is_active ORDER BY c.probation_end_date DESC NULLS LAST;

-- after: exactly one new row
SELECT count(*) FROM public.notifications;   -- expect 31
```

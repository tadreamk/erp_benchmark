---
id: post_l3_071
category: POST
difficulty: L3
tables: [notification_recipients, notifications, equipment_management, employees]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add the analytics licence holder's manager as a recipient of the licence renewal notice.

## Expected API calls

1. `GET /equipment-management`
2. `GET /employees`
3. `GET /notification-settings/notifications`
4. `POST /notification-settings/notifications/{id}/recipients`

## Ground truth

**Created in:** `notification_recipients`

| Column | Value | Source |
|---|---|---|
| `notification_id` | the Licence renewal due notice | agent |
| `username` | `charles` | agent |
| `is_read` | `false` | default |
| `is_dismissed` | `false` | default |

**Row count:** `notification_recipients` goes from 31 to 32.

**Side effects:** None.

**Graded strictly:** exactly one new row, `notification_id`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The licence is assigned to `ivan`; `ivan`'s manager is `charles`; the renewal notice's recipients are checked.

**Discriminators.** The renewal notice's only recipient is `felix`, who dismissed it. `Equipment assigned` is the other equipment notice and concerns `steve`'s laptop. Adding `ivan`, the holder, instead of the holder's manager misreads the query.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `notification-settings` and `equipment-management`.

**Tables (4 → L3).** `equipment_management` and `employees` resolve the person, `notifications` the notice, `notification_recipients` the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT eq.description, eq.assigned_username, e.manager_username, n.title, string_agg(r.username, ',') AS recipients FROM equipment_management eq JOIN employees e ON e.username=eq.assigned_username JOIN notifications n ON n.entity_id=eq.id LEFT JOIN notification_recipients r ON r.notification_id=n.id WHERE eq.category='software' GROUP BY eq.description, eq.assigned_username, e.manager_username, n.title;

-- after: exactly one new row
SELECT count(*) FROM public.notification_recipients;   -- expect 32
```

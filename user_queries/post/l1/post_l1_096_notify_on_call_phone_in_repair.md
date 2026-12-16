---
id: post_l1_096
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

Let everyone know the on-call iPhone is in for repair, so on-call goes to the backup phone this week.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `POST /notification-settings/notifications`

## Ground truth

**Created in:** `notifications`

| Column | Value | Source |
|---|---|---|
| `notification_type` | a key in the equipment_* family | agent |
| `entity_type` | `equipment` | agent |
| `entity_id` | the iPhone 16 on-call handset asset id | agent |
| `title` | free text saying the on-call phone is in repair | agent |
| `message` | optional; may be null | agent |
| `extra_data` | `{}` | default |
| `created_by` | `charles` | server |

**Row count:** `notifications` goes from 30 to 31.

**Side effects:** None. Recipients are a separate write.

**Graded strictly:** exactly one new row, `notification_type`, `entity_type`, `entity_id`, `title`, `message`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Equipment notices use `entity_type = 'equipment'`; the entity is the handset that is in repair.

**Discriminators.** Two iPhones are on the register: `SYNP9K4PHN01`, the on-call iPhone 16, is `in_repair`; `SYNP9K4PHN02`, an iPhone 15, is `lost`. Pointing the notice at the lost phone sends people to the wrong record. The existing equipment notices (`Equipment assigned`, `Licence renewal due`) concern other assets.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `notification-settings`.

**Tables (1 → L1).** `notifications` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT notification_type, entity_type, title FROM notifications WHERE entity_type='equipment' ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.notifications;   -- expect 31
```

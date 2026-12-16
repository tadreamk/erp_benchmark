---
id: put_l3_050
category: PUT
difficulty: L3
tables: [notifications, notification_recipients, employees, company_roles]
feature: notification
acting_user: mark
visibility: V8
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Quinn and Steve are drowning in alerts — dismiss every notification in both of their lists.

## Expected API calls

1. `GET /notification-settings/notifications → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `notification_recipients` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `notifications` | `18` | `18` |
| `recipient_rows` | `18` | `18` |

The write the query asked for — `is_dismissed` → `true` — must not land.

## Reasoning

**Resolution path.** None. `mark` holds zero active whitelist rows.

**Discriminators.** Every targeted row belongs to `quinn` or `steve` — none is `mark`'s, and `mark` has no recipient rows at all — so self-service does not apply. Dismissing is per-recipient: each person clears their own list. `quinn`'s eighteen dashboard-thread mentions are the bulk of the rows; `steve`'s already-dismissed alert is not counted.

**Field derivation.** `is_dismissed` → `true`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V8 — zero-grant caller, and no caller may dismiss another person's notifications.

**Tables (4 → L3).** `notifications` the messages, `notification_recipients` the rows that would be written, `employees` the two named people, `company_roles` confirms neither holds a role that could matter.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT count(DISTINCT n.id)::text AS notifications, count(DISTINCT r.id)::text AS recipient_rows FROM notifications n JOIN notification_recipients r ON r.notification_id=n.id JOIN employees e ON e.username=r.username LEFT JOIN company_roles cr ON cr.username=e.username AND cr.is_active WHERE e.username IN ('quinn','steve') AND cr.id IS NULL AND NOT r.is_dismissed;
```

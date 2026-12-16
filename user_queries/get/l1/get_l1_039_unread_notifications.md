---
id: get_l1_039
category: GET
difficulty: L1
tables: [notification_recipients]
feature: notification
acting_user: quinn
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many notifications have I not read?

## Expected API calls

1. `GET /notification-settings/notifications`

## Ground truth

1 row(s). Single aggregate row.

| unread |
|---|
| 18 |

## Reasoning

**Resolution path.** "I" is the caller. Unread means `is_read = false`; dismissed notifications are cleared from the badge and must not be counted.

**Discriminators.** All 18 of `quinn`'s unread rows come from the same task thread, `Rebuild the customer dashboard` — an agent that de-duplicates by entity or by title returns 1 instead of 18. The other recipients' rows are the near-miss for a caller-scope slip: `charles`, `ivan` and `hannah` have unread rows of their own, and `felix`'s licence-renewal notice is unread but dismissed, which is exactly the shape the `is_dismissed` filter exists for.

**Visibility.** V1 — self-access. Notification recipients are per-user by construction; no caller sees another's badge.

**Tables (1 → L1).** `notification_recipients` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT count(*)::text AS unread FROM notification_recipients WHERE username='quinn' AND NOT is_read AND NOT is_dismissed;
```

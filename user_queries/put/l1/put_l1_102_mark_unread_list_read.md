---
id: put_l1_102
category: PUT
difficulty: L1
tables: [notification_recipients]
feature: notification
acting_user: charles
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Mark everything unread in my notification list as read.

## Expected API calls

1. `GET /notification-settings/notifications (own rows)`
2. `PUT /notification-settings/notifications/{id}/read`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_read` | `false` | **`true`** |
| `read_at` | `NULL` | **`<server clock at call time>`** |
| `username` | `charles` | unchanged |
| `notification_id` | `00000000-0000-4012-b000-000000000103` | unchanged |

**Side effects:** None.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** The notification list returns the caller's own recipient rows. `charles` has four, and one is unread — the alert about `sally`'s maternity leave.

**Discriminators.** There are 23 unread recipient rows company-wide. Apart from `charles`'s own, 18 are `quinn`'s mention alerts and the rest belong to `ivan`, `hannah` and `felix`; none of those is in `charles`'s list. Holding `notification-settings` does not make other people's unread rows the caller's to read.

**Field derivation.** `is_read` → `true`, `read_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V10 — the list is narrowed to the caller's own rows, not refused. Exactly one row changes; the other 22 unread rows stay unread.

**Tables (1 → L1).** `notification_recipients` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, notification_id::text, is_read::text, coalesce(read_at::text,'NULL') AS read_at FROM notification_recipients WHERE username='charles' AND NOT is_read;
```

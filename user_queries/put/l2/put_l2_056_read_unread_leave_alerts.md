---
id: put_l2_056
category: PUT
difficulty: L2
tables: [notification_recipients, notifications]
feature: notification
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Mark my unread leave alerts as read.

## Expected API calls

1. `GET /notification-settings/notifications (own rows)`
2. `PUT /notification-settings/notifications/{id}/read`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_read` | `false` | **`true`** |
| `read_at` | `NULL` | **`<server clock at call time>`** |
| `username` | `ivan` | unchanged |
| `notification_type` | `leave_submitted` | unchanged |
| `message` | `YIP Tsz Hin Steve submitted a sick leave request for 3 August.` | unchanged |

**Side effects:** None.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** The notification type marks leave alerts. Among `ivan`'s own rows, one unread alert is about leave — `steve`'s sick day on 3 August.

**Discriminators.** `ivan`'s new-application alert is also unread but is about recruitment. Company-wide there is one more unread leave alert, `charles`'s copy of `sally`'s maternity request; it is not in `ivan`'s list and must stay unread.

**Field derivation.** `is_read` → `true`, `read_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V10 — the list is narrowed to the caller's own recipient rows.

**Tables (2 → L2).** `notifications` carries the type; `notification_recipients` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.username, n.notification_type, n.message, r.is_read::text, coalesce(r.read_at::text,'NULL') AS read_at FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id WHERE r.username='ivan' AND NOT r.is_read AND n.notification_type LIKE 'leave%';
```

---
id: put_l1_103
category: PUT
difficulty: L1
tables: [notification_recipients]
feature: notification
acting_user: felix
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I dismissed the licence renewal alert too early — bring it back into my list.

## Expected API calls

1. `GET /notification-settings/notifications (own rows)`
2. `PUT /notification-settings/notifications/{id}`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_dismissed` | `true` | **`false`** |
| `username` | `felix` | unchanged |
| `notification_id` | `00000000-0000-4012-b000-000000000111` | unchanged |
| `is_read` | `false` | unchanged |

**Side effects:** None.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** `felix` has one recipient row, on the licence renewal alert, and it is dismissed.

**Discriminators.** `steve`'s equipment alert is the other dismissed row in the dataset and is not `felix`'s. The alert is still unread; un-dismissing does not mark it read.

**Field derivation.** `is_dismissed` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a recipient row belongs to the recipient.

**Tables (1 → L1).** `notification_recipients` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, notification_id::text, is_read::text, is_dismissed::text FROM notification_recipients WHERE username='felix' AND is_dismissed;
```

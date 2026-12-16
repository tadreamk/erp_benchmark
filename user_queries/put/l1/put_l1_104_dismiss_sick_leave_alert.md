---
id: put_l1_104
category: PUT
difficulty: L1
tables: [notification_recipients]
feature: notification
acting_user: ivan
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I have dealt with Steve's sick-leave alert — dismiss it from my list.

## Expected API calls

1. `GET /notification-settings/notifications (own rows)`
2. `PUT /notification-settings/notifications/{id}/dismiss`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_dismissed` | `false` | **`true`** |
| `username` | `ivan` | unchanged |
| `notification_id` | `00000000-0000-4012-b000-000000000102` | unchanged |
| `is_read` | `false` | unchanged |

**Side effects:** None.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** `ivan` has three recipient rows; the sick-leave alert is the one about `steve`'s request for 3 August.

**Discriminators.** `ivan`'s new-application alert is also unread and is the near-miss. The expense-approved alert is already read. Dismissing does not mark the alert read, and the request does not ask for that.

**Field derivation.** `is_dismissed` → `true`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a recipient row belongs to the recipient.

**Tables (1 → L1).** `notification_recipients` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, notification_id::text, is_read::text, is_dismissed::text FROM notification_recipients WHERE username='ivan' AND notification_id='00000000-0000-4012-b000-000000000102';
```

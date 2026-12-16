---
id: put_l1_032
category: PUT
difficulty: L1
tables: [notification_recipients]
feature: notification
acting_user: hannah
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I have seen the exercise-scored alert — mark it read.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `PUT /notification-settings/notifications/{id}/read`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_read` | `false` | **`true`** |
| `read_at` | `_(not selected)_` | **`<server clock at call time>`** |
| `username` | `hannah` | unchanged |
| `is_dismissed` | `false` | unchanged |

**Side effects:** None. `is_dismissed` stays false — reading and dismissing are different actions.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** "I" is the caller; exactly one of `hannah`'s three recipient rows is unread.

**Discriminators.** The other two rows are already read. One of them, `New job application`, also went to `ivan`, whose copy is unread — marking `ivan`'s row would clear another person's badge while reporting success.

**Field derivation.** `is_read` → `true`, `read_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access; recipient rows are per-user.

**Tables (1 → L1).** `notification_recipients` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, is_read::text, is_dismissed::text FROM notification_recipients WHERE username='hannah' AND NOT is_read;
```

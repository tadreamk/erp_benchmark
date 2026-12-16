---
id: put_l1_016
category: PUT
difficulty: L1
tables: [notification_recipients]
feature: notification
acting_user: charles
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I do not need the cancelled-onboarding alert in my list any more — dismiss it.

## Expected API calls

1. `GET /notification-settings/notifications`
2. `PUT /notification-settings/notifications/{id}/dismiss`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_dismissed` | `false` | **`true`** |
| `username` | `charles` | unchanged |
| `is_read` | `true` | unchanged |

**Side effects:** None. Dismissing is not the same as reading: `is_read` stays as it is.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** "My list" is the caller's own recipient rows. The `onboarding_cancelled` notification went to `charles` alone, so the caller plus the notification type resolves one row.

**Discriminators.** `charles` holds three other recipient rows — two leave-submitted alerts and the analytics-licence expense alert — none of which was asked about. `hannah`'s `Onboarding confirmed` alert is the nearest miss by wording, but it concerns a different onboarding and belongs to someone else. `steve` and `felix` hold the only rows already dismissed; touching either would clear another person's list.

**Field derivation.** `is_dismissed` → `true`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access. Recipient rows are per-user by construction.

**Tables (1 → L1).** `notification_recipients` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, is_read::text, is_dismissed::text FROM notification_recipients WHERE username='charles' AND is_dismissed=false AND notification_id='00000000-0000-4012-b000-000000000115';
```

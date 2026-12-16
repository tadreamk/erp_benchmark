---
id: put_l3_070
category: PUT
difficulty: L3
tables: [notification_recipients, notifications, onboarding_workflows, job_application_workflows]
feature: notification
acting_user: hannah
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Dismiss my alert about the CEO confirming the onboarding of the candidate we accepted.

## Expected API calls

1. `GET /notification-settings/notifications (own rows)`
2. `GET /onboarding`
3. `PUT /notification-settings/notifications/{id}/dismiss`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_dismissed` | `false` | **`true`** |
| `username` | `hannah` | unchanged |
| `notification_type` | `onboarding_ceo_confirmed` | unchanged |
| `is_read` | `true` | unchanged |

**Side effects:** None.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** The accepted candidate is `doris`; the CEO-confirmed alert about `doris`'s onboarding has a row for `hannah`, already read.

**Discriminators.** `charles`'s row on the cancelled-onboarding alert is the other onboarding alert and is not `hannah`'s. Dismissing does not change `is_read`.

**Field derivation.** `is_dismissed` → `true`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a recipient row belongs to the recipient.

**Tables (4 → L3).** `job_application_workflows` identifies the accepted candidate, `onboarding_workflows` the onboarding, `notifications` the alert, and `notification_recipients` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.username, n.notification_type, r.is_read::text, r.is_dismissed::text FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id JOIN onboarding_workflows o ON o.id=n.entity_id JOIN job_application_workflows w ON w.username=o.talent_username WHERE r.username='hannah' AND n.notification_type='onboarding_ceo_confirmed' AND w.status='accepted';
```

---
id: put_l3_053
category: PUT
difficulty: L3
tables: [notification_recipients, notifications, job_application_workflows, job_applications]
feature: notification
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Dismiss my alert about the backend applicant who has only just applied.

## Expected API calls

1. `GET /notification-settings/notifications (own rows)`
2. `GET /job-applications`
3. `PUT /notification-settings/notifications/{id}/dismiss`

## Ground truth

**Target record:** one row in `notification_recipients`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_dismissed` | `false` | **`true`** |
| `username` | `ivan` | unchanged |
| `message` | `LAM Chi Keung Gordon applied for Senior Backend Engineer.` | unchanged |
| `is_read` | `false` | unchanged |

**Side effects:** None.

`notification_recipients` holds 31 rows; exactly one changes.

## Reasoning

**Resolution path.** The applicant who has only just applied is `gordon`, at `submitted`. One notification is about `gordon`'s application, and `ivan` has a row on it.

**Discriminators.** `hannah` has a row on the same notification; it is not in `ivan`'s list and must stay as it is. `ivan`'s alert about `steve`'s sick leave is the other unread row in the list and is not about a candidate.

**Field derivation.** `is_dismissed` → `true`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V10 — the list is narrowed to the caller's own rows. Exactly one row changes.

**Tables (4 → L3).** `job_application_workflows` and `job_applications` identify the new applicant, `notifications` the alert about them, and `notification_recipients` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.username, n.message, r.is_read::text, r.is_dismissed::text FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id JOIN job_application_workflows w ON w.id=n.entity_id JOIN job_applications a ON w.job_application_ids ? a.id::text WHERE r.username='ivan' AND w.status='submitted';
```

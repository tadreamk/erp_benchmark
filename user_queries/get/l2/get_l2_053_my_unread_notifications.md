---
id: get_l2_053
category: GET
difficulty: L2
tables: [notification_recipients, notifications]
feature: notification
acting_user: hannah
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which of my notifications have I not read yet, and what were they about?

## Expected API calls

1. `GET /notification-settings/notifications`

## Ground truth

1 row(s). Ordered by notification `created_at`.

| title | message |
|---|---|
| Exercise scored | CHU Tin Lok Samuel scored 85 on "Backend: rate-limited API". |

## Reasoning

**Resolution path.** Read state is per recipient, in `notification_recipients`; the title and message live on the parent notification.

**Discriminators.** `hannah` has three notifications and has read two — `New job application` and `Onboarding confirmed` — so they must not appear. `New job application` is the nearest miss: it went to `hannah` and `ivan`, and `ivan` has **not** read it, so reading `is_read` off the wrong recipient row puts it back. The 18 unread mention notifications belong to `quinn`.

**Visibility.** V1 — self-access. Each caller sees only their own recipient rows.

**Tables (2 → L2).** `notification_recipients` supplies the caller's read state; `notifications` supplies what each one was about.

## Verification SQL

```sql
SELECT n.title, n.message FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id WHERE r.username='hannah' AND NOT r.is_read AND NOT r.is_dismissed ORDER BY n.created_at;
```

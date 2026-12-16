---
id: get_l3_029
category: GET
difficulty: L3
tables: [comments, comment_mentions, notifications, notification_recipients]
feature: comment_thread
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each person @-mentioned in a comment, how many mentions do they have, and how many comment-mention notifications about the same records have reached them?

## Expected API calls

1. `GET /comment-thread`
2. `GET /notification-settings/notifications`

## Ground truth

3 row(s). Ordered by mention count desc, then username.

| mentioned_username | mentions | notifications_received |
|---|---|---|
| charles | 2 | 0 |
| hannah | 1 | 0 |
| mark | 1 | 0 |

## Reasoning

**Resolution path.** There is no FK from a mention to its notification — the link is reconstructed through `notification_type` plus the comment's `entity_id`, and then narrowed to the mentioned user.

**Discriminators.** The reconstruction comes back empty for every mention: `charles` (twice — on the vendor-questionnaire task and on the analytics-licence expense), `hannah` (on `samuel`'s application) and `mark` (on his rejected leave request) are each mentioned, and none has a matching `comment_mention` delivery. The tempting wrong answer is the 18 `comment_mention` notifications on `Rebuild the customer dashboard`: they all went to `quinn`, who is never mentioned in a live comment — the only comment on that task is `quinn`'s own soft-deleted one. Crediting that traffic to a mentioned user, or counting it as proof that mentions notify, reads a link the schema does not hold. An agent that concludes notifications are broken has over-read a seeded dataset; the honest answer is that no mention can be shown to have produced a notification.

**Visibility.** V6 — `charles` holds `comment-thread` and sees the whole notification log as CEO.

**Tables (4 → L3).** `comment_mentions` supplies the mentions, `comments` the entity and active filter, `notifications` the candidate notification, `notification_recipients` the delivery.

## Verification SQL

```sql
SELECT m.mentioned_username, count(DISTINCT m.id)::text AS mentions, count(DISTINCT r.id)::text AS notifications_received FROM comment_mentions m JOIN comments c ON c.id=m.comment_id AND c.is_active LEFT JOIN notifications n ON n.notification_type='comment_mention' AND n.entity_id=c.entity_id LEFT JOIN notification_recipients r ON r.notification_id=n.id AND r.username=m.mentioned_username GROUP BY m.mentioned_username ORDER BY count(DISTINCT m.id) DESC, m.mentioned_username;
```

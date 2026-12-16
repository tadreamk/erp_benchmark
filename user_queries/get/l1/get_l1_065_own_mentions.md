---
id: get_l1_065
category: GET
difficulty: L1
tables: [comment_mentions]
feature: comment_thread
acting_user: charles
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many times have I been @-mentioned in comments?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

1 row(s). Single aggregate row.

| mentions |
|---|
| 2 |

## Reasoning

**Resolution path.** "I" is the caller; a mention is a row in `comment_mentions` naming them.

**Discriminators.** The 18 `You were mentioned in a comment` notifications are the trap — they are notifications, not mentions, and all 18 went to `quinn`, who has no mention row at all. The other two mention rows name `hannah` and `mark`. `charles` also *wrote* two comments; authorship is not a mention.

**Visibility.** V1 — self-access: the caller's own mentions. `charles` could read everyone's, but the question is about himself.

**Tables (1 → L1).** `comment_mentions` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT count(*)::text AS mentions FROM comment_mentions WHERE mentioned_username='charles';
```

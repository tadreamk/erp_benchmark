---
id: get_l2_066
category: GET
difficulty: L2
tables: [comment_mentions, comments]
feature: comment_thread
acting_user: charles
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who has @-mentioned me, and on what kind of record?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

2 row(s). Ordered by date.

| author_username | entity_type |
|---|---|
| felix | expense |
| ivan | task |

## Reasoning

**Resolution path.** The mention row names who was mentioned; the comment row names who wrote it and on what.

**Discriminators.** `felix` mentioned `charles` on the analytics licence expense and `ivan` on the vendor questionnaire task. `charles`'s own two comments mention nobody, and the mentions of `hannah` and `mark` are someone else's.

**Visibility.** V1 — the caller's own mentions.

**Tables (2 → L2).** `comment_mentions` gives the mention; `comments` gives author and record type.

## Verification SQL

```sql
SELECT c.author_username, c.entity_type FROM comment_mentions m JOIN comments c ON c.id=m.comment_id WHERE m.mentioned_username='charles' ORDER BY c.created_at;
```

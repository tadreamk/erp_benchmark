---
id: get_l1_096
category: GET
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who has been commenting the most?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

5 row(s). Ordered by count desc, then `author_username`.

| author_username | comments |
|---|---|
| charles | 2 |
| ivan | 2 |
| felix | 1 |
| mark | 1 |
| sally | 1 |

## Reasoning

**Resolution path.** Count live comments per author.

**Discriminators.** `charles` and `ivan` tie on two each. `quinn` wrote one comment but deleted it, so `quinn` must not appear; counting every row adds `quinn` with one. `hannah` and `steve` have written no comment at all.

**Visibility.** V6.

**Tables (1 → L1).** `comments` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT author_username, count(*)::text AS comments FROM comments WHERE is_active GROUP BY author_username ORDER BY count(*) DESC, author_username;
```

---
id: get_l1_098
category: GET
difficulty: L1
tables: [comment_mentions]
feature: comment_thread
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who gets @-mentioned in comments, and how often?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

3 row(s). Ordered by count desc, then `mentioned_username`.

| mentioned_username | mentions |
|---|---|
| charles | 2 |
| hannah | 1 |
| mark | 1 |

## Reasoning

**Resolution path.** Group `comment_mentions` by the person named.

**Discriminators.** `charles` is mentioned twice (on the vendor task and the licence expense). The 18 `comment_mention` notifications sent to `quinn` are the trap: they are notifications, not mention rows, and `quinn` has no mention at all.

**Visibility.** V6.

**Tables (1 → L1).** `comment_mentions` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT mentioned_username, count(*)::text AS mentions FROM comment_mentions GROUP BY mentioned_username ORDER BY count(*) DESC, mentioned_username;
```

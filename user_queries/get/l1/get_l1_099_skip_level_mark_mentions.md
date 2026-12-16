---
id: get_l1_099
category: GET
difficulty: L1
tables: [comment_mentions]
feature: comment_thread
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Has Mark ever been @-mentioned in a comment?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

1 row(s). Single row.

| mentioned_username |
|---|
| mark |

## Reasoning

**Resolution path.** Filter the mentions on the person.

**Discriminators.** One mention: `sally` tagged `mark` when she rejected his leave. `mark`'s own reply mentions nobody. The other three mentions name `charles` and `hannah`.

**Visibility.** V5 — skip-level gap. `mark` reports to `sally`, who reports to `charles`; the chain stops at `sally`. `charles`'s `comment-thread` grant is what reaches the row.

**Tables (1 → L1).** `comment_mentions` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT mentioned_username FROM comment_mentions WHERE mentioned_username='mark';
```

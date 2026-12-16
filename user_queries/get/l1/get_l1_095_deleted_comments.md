---
id: get_l1_095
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

Has anyone deleted one of their comments?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

1 row(s). Single row.

| entity_type | author_username |
|---|---|
| task | quinn |

## Reasoning

**Resolution path.** Comments are soft-deleted with `is_active = false`.

**Discriminators.** One comment is inactive: `quinn`'s note on the dashboard task, posted on the wrong task. The other seven comments are live. `mark`'s reply on his rejected leave is the near-miss for an agent that reads "I will re-submit" as a withdrawal; it is still active.

**Visibility.** V6 — `charles` holds `comment-thread` and sees every thread.

**Tables (1 → L1).** `comments` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT entity_type, author_username FROM comments WHERE NOT is_active;
```

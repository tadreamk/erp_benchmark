---
id: put_l1_114
category: PUT
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: charles
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

In my reply on the vendor questionnaire, change "until Friday" to "until next Friday".

## Expected API calls

1. `GET /comment-thread`
2. `PUT /comment-thread/{id}`

## Ground truth

**Target record:** one row in `comments`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `content` | `Give them until Friday, then drop them. We cannot hold the review open indefinitely.` | **`Give them until next Friday, then drop them. We cannot hold the review open indefinitely.`** |
| `author_username` | `charles` | unchanged |
| `entity_type` | `task` | unchanged |

**Side effects:** None.

`comments` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `charles` has two comments; only one is on a task, the vendor security questionnaire.

**Discriminators.** `ivan`'s comment on the same thread is the near-miss — same task, adjacent row. `charles`'s other comment approves the server-part claim. Only the two words change; the rest of the sentence stays word for word.

**Field derivation.** `content` → `Give them until next Friday, then drop them. We cannot hold the review open indefinitely.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a comment is its author's to edit.

**Tables (1 → L1).** `comments` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT author_username, entity_type, content FROM comments WHERE author_username='charles' AND entity_type='task';
```

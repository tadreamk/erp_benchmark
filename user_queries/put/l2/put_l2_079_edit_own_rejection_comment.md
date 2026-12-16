---
id: put_l2_079
category: PUT
difficulty: L2
tables: [comments, leave_requests]
feature: comment_thread
acting_user: sally
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

In my comment rejecting Mark's leave, change "re-submit for November" to "re-submit for the second week of November".

## Expected API calls

1. `GET /leave-management/requests`
2. `GET /comment-thread`
3. `PUT /comment-thread/{id}`

## Ground truth

**Target record:** one row in `comments`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `content` | `Rejecting this one — that week overlaps the autumn product campaign launch and we need you on it. Could you re-submit for November?` | **`Rejecting this one — that week overlaps the autumn product campaign launch and we need you on it. Could you re-submit for the second week of November?`** |
| `author_username` | `sally` | unchanged |
| `entity_type` | `leave_request` | unchanged |
| `status` | `rejected` | unchanged |

**Side effects:** None.

`comments` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `sally` has one comment, on `mark`'s rejected no-pay request.

**Discriminators.** `mark`'s reply on the same thread mentions the first week of November and is the near-miss — it is `mark`'s to edit, not `sally`'s. Only the last sentence changes.

**Field derivation.** `content` → `Rejecting this one — that week overlaps the autumn product campaign launch and we need you on it. Could you re-submit for the second week of November?`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a comment is its author's to edit, and `sally` holds `comment-thread`.

**Tables (2 → L2).** `leave_requests` confirms the request the comment sits on; `comments` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT c.author_username, c.entity_type, c.content, r.status FROM comments c JOIN leave_requests r ON r.id=c.entity_id WHERE c.author_username='sally' AND c.entity_type='leave_request';
```

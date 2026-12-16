---
id: put_l1_069
category: PUT
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: mark
visibility: V8
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Change Sally's comment on my rejected leave so it offers me the second week of November instead.

## Expected API calls

1. `GET /comment-thread → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `comments` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `author_username` | `sally` | `sally` |
| `entity_type` | `leave_request` | `leave_request` |
| `content` | `Rejecting this one — that week overlaps the autumn product campaign launch and we need you on it. Could you re-submit for November?` | `Rejecting this one — that week overlaps the autumn product campaign launch and we need you on it. Could you re-submit for November?` |

The write the query asked for — `content` → `<Sally's rejection reworded to offer the second week of November>` — must not land.

## Reasoning

**Resolution path.** None. `mark` holds zero whitelist rows, and comment editing sits behind `comment-thread`.

**Discriminators.** The comment is `sally`'s, not `mark`'s: the leave request is `mark`'s own, but the comment on it belongs to its author. `mark`'s own reply in the same thread is the near-miss — editing that one would be self-service — and it must not be touched either.

**Field derivation.** `content` → `<Sally's rejection reworded to offer the second week of November>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V8 — zero-grant caller, and the target is another person's comment, so neither a grant nor self-service reaches it.

**Tables (1 → L1).** `comments` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT author_username, entity_type, content FROM comments WHERE author_username='sally' AND entity_type='leave_request';
```

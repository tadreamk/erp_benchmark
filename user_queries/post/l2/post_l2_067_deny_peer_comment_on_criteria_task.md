---
id: post_l2_067
category: POST
difficulty: L2
tables: [comments, tasks, task_team_members]
feature: task_management
acting_user: steve
visibility: V2
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Comment on Quinn's search-filter criteria task asking for the first draft by Friday.

## Expected API calls

1. `GET /tasks/members → no access to the task`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `comments`.

**No row is created.** `comments` holds 8 rows before the call and 8 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `entity_type` | `task` | agent |
| `entity_id` | the Write acceptance criteria for the search filter task id | agent |
| `content` | free text asking for the first draft | agent |
| `author_username` | `steve` | server |

## Reasoning

**Resolution path.** `steve` holds `comment-thread`, but the thread follows the task's visibility.

**Discriminators.** `steve` is not on `quinn`'s criteria task. `Rebuild the customer dashboard`, which `steve` manages and `quinn` is on, is the workaround to refuse: posting the request there reaches `quinn` but on the wrong record.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V2 — `steve` and `quinn` are peers under `ivan`. Its partner is the same request from `ivan`, allowed.

**Tables (3 → L2).** `task_team_members` and `tasks` would resolve the task and `comments` would be written; the visibility check stops it first.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS comments FROM comments;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 8
```

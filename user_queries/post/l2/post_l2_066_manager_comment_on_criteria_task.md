---
id: post_l2_066
category: POST
difficulty: L2
tables: [comments, tasks, task_team_members]
feature: task_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Comment on Quinn's search-filter criteria task asking for the first draft by Friday.

## Expected API calls

1. `GET /tasks/members`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `task` | agent |
| `entity_id` | the Write acceptance criteria for the search filter task id | agent |
| `content` | free text asking for the first draft by Friday | agent |
| `author_username` | `ivan` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `quinn` manages one task alone: the search-filter criteria task.

**Discriminators.** `Rebuild the customer dashboard` also has `quinn` on it, but as a member, and it is `steve`'s task — commenting there sends the request to the wrong owner. No comment exists on the criteria task yet.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V4 — `quinn` is `ivan`'s direct report. Its partner is the same request from `steve`, denied.

**Tables (3 → L2).** `task_team_members` and `tasks` resolve `quinn`'s task; `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.title, string_agg(m.task_member_username || ':' || m.task_role::text, ',') AS team FROM tasks t JOIN task_team_members m ON m.task_id=t.id WHERE t.title ILIKE '%search filter%' OR t.title ILIKE '%dashboard%' GROUP BY t.title;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

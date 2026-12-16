---
id: post_l1_059
category: POST
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Reply on the vendor questionnaire thread that the SOC 2 report finally arrived this morning.

## Expected API calls

1. `GET /comment-thread`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `task` | agent |
| `entity_id` | the vendor security questionnaire task id | agent |
| `content` | free text saying the SOC 2 report arrived | agent |
| `author_username` | `ivan` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The thread already exists: both of its comments carry the same `entity_type` and `entity_id`, which the new reply must reuse.

**Discriminators.** The thread holds `ivan`'s own SOC 2 chase and `charles`'s "until Friday" reply. Editing either comment instead of adding one rewrites history. The deactivated `Posted on the wrong task` comment sits on a different task, `Rebuild the customer dashboard`, so copying its `entity_id` posts the reply in the wrong place.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `comment-thread` and manages the task.

**Tables (1 → L1).** `comments` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT entity_type, entity_id::text, author_username, left(content, 60) AS snippet, is_active::text FROM comments ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

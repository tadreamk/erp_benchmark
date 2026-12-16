---
id: post_l2_071
category: POST
difficulty: L2
tables: [comments, job_application_workflows]
feature: comment_thread
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Comment on Wendy's application that the interview panel is being arranged.

## Expected API calls

1. `GET /job-applications`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `job_application_workflow` | agent |
| `entity_id` | wendy's workflow id | agent |
| `content` | free text saying the interview panel is being arranged | agent |
| `author_username` | `hannah` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The comment hangs on `wendy`'s workflow, the record the recruitment team reads.

**Discriminators.** `wendy`'s workflow is at `exercise_scored` and has no comments. The only workflow with a comment is `samuel`'s (by `ivan`), which is the thread an agent might reply on by mistake. `wendy`'s onboarding row is a different record and is not the target.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `job-applications` and `comment-thread`.

**Tables (2 → L2).** `job_application_workflows` resolves the entity id; `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT w.username, w.status, count(c.id)::text AS comments FROM job_application_workflows w LEFT JOIN comments c ON c.entity_id=w.id GROUP BY w.id, w.username, w.status ORDER BY w.username;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

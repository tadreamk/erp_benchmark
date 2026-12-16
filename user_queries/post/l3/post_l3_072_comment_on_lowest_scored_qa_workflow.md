---
id: post_l3_072
category: POST
difficulty: L3
tables: [comments, job_application_workflows, job_applications, job_posts]
feature: comment_thread
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Comment on the workflow of the QA candidate with the lowest exercise score that the rejection letter has been sent.

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`
3. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `job_application_workflow` | agent |
| `entity_id` | karen's workflow id | agent |
| `content` | free text saying the rejection letter was sent | agent |
| `author_username` | `hannah` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Among scored QA candidates the lowest is `karen` (52), already `rejected`.

**Discriminators.** `wendy` (68) is the other scored QA candidate. `alfred` has submitted but is unscored; an unscored candidate is not the lowest score. The only workflow comment today is `ivan`'s on `samuel`'s backend workflow, which is the wrong thread.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `job-applications` and `comment-thread`.

**Tables (4 → L3).** `job_posts`, `job_applications` and `job_application_workflows` find the candidate; `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT w.username, w.status, w.exercise_score::text FROM job_application_workflows w JOIN job_applications a ON a.id=(w.job_application_ids->>0)::uuid JOIN job_posts p ON p.id=a.job_post_id WHERE p.title='Quality Assurance Engineer' ORDER BY w.exercise_score NULLS LAST;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

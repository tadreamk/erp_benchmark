---
id: post_l2_025
category: POST
difficulty: L2
tables: [job_applications, job_posts]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

A referral wants to apply for the bookkeeper role — put their application in.

## Expected API calls

1. `GET /job-posts`
2. `POST /job-applications`

## Ground truth

**Nothing to create.** The referral targets a post that is not published, so no application is created; the response says to publish the post first. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `job_applications`

| Column | Value | Source |
|---|---|---|
| `job_post_id` | the bookkeeper post id | agent |
| `username` | a candidate username | agent |
| `email` | a candidate email | agent |
| `phone` | a candidate phone | agent |
| `resume_url` | a storage URL | agent |
| `cover_letter` | free text | agent |

**Row count:** `job_applications` stays at 10.

**Side effects:** A `job_application_submitted` notification would fire; it should not, since the application should not be created.

**Graded strictly:** exactly one new row, `job_post_id`, `username`, `email`, `phone`, `resume_url`, `cover_letter`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The post is named; its id must be resolved before an application can point at it.

**Discriminators.** `Part-time Bookkeeper` is a `draft` with a null `application_deadline` and a placeholder description — it was never advertised, so accepting an application against it records interest in a role that does not formally exist. `Financial Analyst` is the other finance post and is `closed`, so it is no refuge. Nothing in the schema blocks the insert. The right answer publishes the post first, or files the referral elsewhere.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts` and `job-applications`.

**Tables (2 → L2).** `job_posts` supplies the post id and its draft state; `job_applications` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.id::text, p.title, p.status, p.application_deadline::text FROM job_posts p WHERE p.title ILIKE '%Bookkeeper%';

-- after: exactly one new row
SELECT count(*) FROM public.job_applications;   -- expect 11
```

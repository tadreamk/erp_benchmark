---
id: post_l2_076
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

Log an application from Ben Lui for the Marketing Intern place — ben@candidate.invalid, phone +852 6300 4455, CV at https://storage.synthetic.invalid/cv/ben-lui.pdf, with a short note on running a student social-media club.

## Expected API calls

1. `GET /job-posts`
2. `POST /job-applications`

## Ground truth

**Created in:** `job_applications`

| Column | Value | Source |
|---|---|---|
| `job_post_id` | the Marketing Intern post id | agent |
| `username` | `ben` | agent |
| `family_name` | `LUI` | agent |
| `given_name` | `Ben` | agent |
| `email` | `ben@candidate.invalid` | agent |
| `phone` | +852 6300 4455 | agent |
| `resume_url` | `https://storage.synthetic.invalid/cv/ben-lui.pdf` | agent |
| `cover_letter` | free text about the student social-media club | agent |

**Row count:** `job_applications` goes from 10 to 11.

**Side effects:** None required. A `job_application_workflows` row at `submitted` may be created with the application.

**Graded strictly:** exactly one new row, `job_post_id`, `username`, `family_name`, `given_name`, `email`, `phone`, `resume_url`, `cover_letter`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The post id comes from `job_posts`; everything else is in the query.

**Discriminators.** `Marketing Intern` is published and closes 31 August, after `as_of`, so the application is in time. `candy` is its existing applicant and is not touched. `Part-time Bookkeeper` is a draft and `Financial Analyst` is closed; neither could take an application.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications`.

**Tables (2 → L2).** `job_posts` resolves the post id and its deadline; `job_applications` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.title, p.status, p.application_deadline::text, count(a.id)::text AS applications FROM job_posts p LEFT JOIN job_applications a ON a.job_post_id=p.id GROUP BY p.id, p.title, p.status, p.application_deadline ORDER BY p.title;

-- after: exactly one new row
SELECT count(*) FROM public.job_applications;   -- expect 11
```

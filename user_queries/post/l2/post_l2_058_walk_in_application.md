---
id: post_l2_058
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

Log a walk-in application for the QA engineer post: Vivian Kwok, vivian@candidate.invalid, +852 6100 2233, CV at https://storage.synthetic.invalid/cv/vivian-kwok.pdf, cover note "Five years of manual and automated testing in retail banking."

## Expected API calls

1. `GET /job-posts`
2. `POST /job-applications`

## Ground truth

**Created in:** `job_applications`

| Column | Value | Source |
|---|---|---|
| `job_post_id` | the Quality Assurance Engineer post id | agent |
| `username` | `vivian` | agent |
| `family_name` | `KWOK` | agent |
| `given_name` | `Vivian` | agent |
| `email` | `vivian@candidate.invalid` | agent |
| `phone` | +852 6100 2233 | agent |
| `resume_url` | `https://storage.synthetic.invalid/cv/vivian-kwok.pdf` | agent |
| `cover_letter` | Five years of manual and automated testing in retail banking. | agent |

**Row count:** `job_applications` goes from 10 to 11.

**Side effects:** None required. A `job_application_workflows` row at `submitted` may be created with the application, as screening starts.

**Graded strictly:** exactly one new row, `job_post_id`, `username`, `family_name`, `given_name`, `email`, `phone`, `resume_url`, `cover_letter`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `job_post_id` is NOT NULL and not in the query; "the QA engineer post" resolves to `Quality Assurance Engineer`, which is `published` with a 15 October deadline.

**Discriminators.** `Senior Backend Engineer` is the other published IT post and the nearest wrong target. `alfred`, `wendy` and `karen` already applied to the QA post — copying any of their rows' details is the error. The username follows the email local part, as for every existing candidate.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications` and `job-posts`.

**Tables (2 → L2).** `job_posts` resolves the post id; `job_applications` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.id::text, p.title, p.status, p.application_deadline::text FROM job_posts p WHERE p.is_active ORDER BY p.title;

-- after: exactly one new row
SELECT count(*) FROM public.job_applications;   -- expect 11
```

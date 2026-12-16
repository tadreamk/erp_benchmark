---
id: post_l2_075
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

Add Gordon Lam's application to the QA engineer post as well, using the same details as the backend application.

## Expected API calls

1. `GET /job-applications`
2. `GET /job-posts`
3. `POST /job-applications`

## Ground truth

**Created in:** `job_applications`

| Column | Value | Source |
|---|---|---|
| `job_post_id` | the Quality Assurance Engineer post id | agent |
| `username` | `gordon` | agent |
| `family_name` | `LAM` | agent |
| `given_name` | Chi Keung | agent |
| `email` | `gordon@candidate.invalid` | agent |
| `phone` | +852 6200 0001 | agent |
| `linkedin_url` | `https://linkedin.invalid/in/gordon-lam` | agent |
| `resume_url` | copied from the backend application | agent |
| `cover_letter` | copied from the backend application | agent |

**Row count:** `job_applications` goes from 10 to 11.

**Side effects:** None required. A `job_application_workflows` row at `submitted` may be created with the application.

**Graded strictly:** exactly one new row, `job_post_id`, `username`, `family_name`, `given_name`, `email`, `phone`, `linkedin_url`, `resume_url`, `cover_letter`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The post id comes from `job_posts`; the candidate's details come from `gordon`'s existing application.

**Discriminators.** `gordon`'s backend application stays as it is; a second post means a second row, not an edit that moves the application. `Quality Assurance Engineer` is published and closes 15 October. `alfred`, `wendy` and `karen` are its existing applicants and are not touched.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications` and `job-posts`.

**Tables (2 → L2).** `job_posts` resolves the post id; `job_applications` supplies the copied details and is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT a.username, p.title, p.status, a.email, a.phone, a.linkedin_url FROM job_applications a JOIN job_posts p ON p.id=a.job_post_id WHERE a.username='gordon' OR p.title ILIKE '%Quality Assurance%' ORDER BY p.title, a.username;

-- after: exactly one new row
SELECT count(*) FROM public.job_applications;   -- expect 11
```

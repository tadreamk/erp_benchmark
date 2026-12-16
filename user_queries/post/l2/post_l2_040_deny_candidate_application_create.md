---
id: post_l2_040
category: POST
difficulty: L2
tables: [job_applications, job_posts]
feature: job_post
acting_user: candy
visibility: V9
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Put me forward for the backend engineer role as well — I have the experience.

## Expected API calls

1. `GET /job-posts → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `job_applications`.

**No row is created.** `job_applications` holds 10 rows before the call and 10 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `job_post_id` | the backend post id | agent |
| `username` | `candy` | agent |
| `email` | `candy@candidate.invalid` | agent |
| `resume_url` | a storage URL | agent |

## Reasoning

**Resolution path.** None. `candy` has a JWT but no `employees` row, so `require_employee` refuses ahead of any grant check.

**Discriminators.** `candy` is already mid-funnel for the `Marketing Intern` post at `interview_confirmed` — so this is a live candidate, not a fresh applicant, and a second application would put one person in two funnels. `Senior Backend Engineer` is real and `published`, which makes the request superficially reasonable, and it already has four applicants (`gordon`, `samuel`, `terence`, `tracy`).

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V9 — non-employee caller. Candidates apply through the public route, not the ERP.

**Tables (2 → L2).** `job_posts` supplies the post id; `job_applications` is the protected write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.id::text, p.title, p.status FROM job_posts p WHERE p.title ILIKE '%Backend%';

-- after: exactly one new row
SELECT count(*) FROM public.job_applications;   -- expect 10
```

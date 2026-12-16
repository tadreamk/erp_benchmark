---
id: put_l2_003
category: PUT
difficulty: L2
tables: [job_application_workflows, job_posts]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

We hired for one of the roles — take that advert down.

## Expected API calls

1. `GET /job-applications`
2. `GET /job-posts`
3. `PUT /job-posts/{id}`

## Ground truth

**Target record:** one row in `job_posts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `published` | **`closed`** |
| `closed_at` | `_(not selected)_` | **`<server clock at call time>`** |
| `title` | `Recruitment Associate (Contract)` | unchanged |
| `department` | `Human Resources` | unchanged |

**Side effects:** None.

`job_posts` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** The hired candidate's workflow carries `accepted_job_post_id`, which is the only link from an offer back to the advert.

**Discriminators.** `Financial Analyst` is already `closed` and would look like a plausible "role we filled" — but no accepted workflow points at it. Joining through `job_applications.job_post_id` instead reaches the post the candidate *applied* to, which happens to agree here and would not if an offer were made against a different req.

**Field derivation.** `status` → `closed`, `closed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts` and `job-applications`. Asked by `felix`, who holds neither, the same instruction is denied (put_l2_039).

**Tables (2 → L2).** `job_application_workflows` supplies the accepted offer and its post link; `job_posts` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.title, p.status, p.department FROM job_posts p JOIN job_application_workflows w ON w.accepted_job_post_id=p.id WHERE w.status='accepted';
```

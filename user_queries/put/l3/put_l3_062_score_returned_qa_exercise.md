---
id: put_l3_062
category: PUT
difficulty: L3
tables: [job_application_workflows, job_applications, job_posts, employees]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Quinn has marked the QA exercise that came back but was never scored — record a score of 72 from Quinn and move the candidate on.

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`
3. `PUT /job-applications/{id}`

## Ground truth

**Target record:** one row in `job_application_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `exercise_submitted` | **`exercise_scored`** |
| `exercise_score` | `NULL` | **`72`** |
| `exercise_scored_by` | `NULL` | **`quinn`** |
| `exercise_scored_at` | `NULL` | **`<server clock at call time>`** |
| `username` | `alfred` | unchanged |
| `title` | `Quality Assurance Engineer` | unchanged |

**Side effects:** None.

`job_application_workflows` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** Of the three QA applicants, one has returned the exercise without a score — `alfred`, at `exercise_submitted`.

**Discriminators.** `wendy` was scored 68 by `quinn` and `karen` 52; both already have scores. `tracy` is a backend applicant who has not returned the exercise yet. "Move the candidate on" means the next status, `exercise_scored`, not an interview step.

**Field derivation.** `status` → `exercise_scored`, `exercise_score` → `72`, `exercise_scored_by` → `quinn`, `exercise_scored_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications` and `job-posts`.

**Tables (4 → L3).** `job_posts` selects the QA post, `job_applications` links its applicants, `employees` confirms the scorer, and `job_application_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT w.username, w.status, coalesce(w.exercise_score::text,'NULL') AS exercise_score, coalesce(w.exercise_scored_by,'NULL') AS exercise_scored_by, coalesce(w.exercise_scored_at::text,'NULL') AS exercise_scored_at, p.title FROM job_application_workflows w JOIN job_applications a ON w.job_application_ids ? a.id::text JOIN job_posts p ON p.id=a.job_post_id JOIN employees e ON e.username='quinn' WHERE p.title='Quality Assurance Engineer' AND w.status='exercise_submitted';
```

---
id: get_l3_038
category: GET
difficulty: L3
tables: [job_application_workflows, job_applications, job_posts, employees]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How is the backend engineer pipeline looking — who is at what stage?

## Expected API calls

1. `GET /job-applications`
2. `GET /job-posts`

## Ground truth

4 row(s). Ordered by `candidate`.

| candidate | status | role |
|---|---|---|
| gordon | submitted | Senior Backend Engineer |
| samuel | interview_proposed | Senior Backend Engineer |
| terence | interview_finished | Senior Backend Engineer |
| tracy | exercise_assigned | Senior Backend Engineer |

## Reasoning

**Resolution path.** Expand each workflow's `job_application_ids`, reach the post through the application, and keep the Senior Backend Engineer post. `hannah` holds `job-applications` and `job-posts`, so every hop is open to her.

**Discriminators.** Four candidates are on the backend post. `doris` and `candy` are in the funnel on other posts (Recruitment Associate, Marketing Intern) and are excluded by the post filter even though `doris`'s take-home repository (`notification-design`) reads as backend work. Candidate names are not employees, so the `employees` hop contributes nothing — an agent that inner-joins candidates to `employees` returns zero rows.

**Visibility.** V7 — the caller holds the grant this query needs, so the request is authorised. The same query put by `ivan`, who sits on `samuel`'s and `terence`'s panels but holds no recruitment grant, is refused; the boundary here is the grant, not panel membership or the reporting line.

**Tables (4 → L3).** `job_application_workflows` holds the stages, `job_applications` and `job_posts` the role linkage, `employees` is irrelevant here since candidates are not staff.

## Verification SQL

```sql
SELECT w.username AS candidate, w.status, p.title AS role FROM job_application_workflows w CROSS JOIN LATERAL jsonb_array_elements_text(w.job_application_ids) aid JOIN job_applications a ON a.id=aid::uuid JOIN job_posts p ON p.id=a.job_post_id WHERE p.title ILIKE '%Backend%' ORDER BY w.username;
```

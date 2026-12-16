---
id: get_l3_054
category: GET
difficulty: L3
tables: [job_application_workflows, job_applications, job_posts, employees]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which candidates had one of Ivan's engineers on their interview panel, and for which post?

## Expected API calls

1. `GET /employees`
2. `GET /job-applications/workflows`
3. `GET /job-applications`
4. `GET /job-posts`

## Ground truth

1 row(s). Ordered by candidate.

| candidate | post |
|---|---|
| terence | Senior Backend Engineer |

## Reasoning

**Resolution path.** "Ivan's engineers" are his reports in `employees`; panels are the `interviewers` JSON array on the workflow.

**Discriminators.** `samuel`'s panel is `ivan` and `hannah` — `ivan` himself is not one of his engineers. `quinn` scored two exercises but sat on no panel; scoring is not interviewing. Only `terence`'s panel includes an engineer (`steve`).

**Visibility.** V6.

**Tables (4 → L3).** `employees` gives the engineers, `job_application_workflows` the panels, `job_applications` and `job_posts` the post.

## Verification SQL

```sql
SELECT w.username AS candidate, jp.title AS post FROM job_application_workflows w JOIN job_applications a ON w.job_application_ids ? a.id::text JOIN job_posts jp ON jp.id=a.job_post_id JOIN employees e ON w.interviewers @> jsonb_build_array(jsonb_build_object('username', e.username)) WHERE e.manager_username='ivan' ORDER BY w.username;
```

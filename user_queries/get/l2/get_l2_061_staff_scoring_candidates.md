---
id: get_l2_061
category: GET
difficulty: L2
tables: [job_application_workflows, employees]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which of our staff have scored candidates, and on how many applications?

## Expected API calls

1. `GET /job-applications/workflows`
2. `GET /employees`

## Ground truth

3 row(s). Ordered by count desc, then name.

| preferred_name | workflows_scored |
|---|---|
| HO Chi Wai Ivan | 2 |
| TAM Hoi Ying Quinn | 2 |
| WONG Sze Man Hannah | 1 |

## Reasoning

**Resolution path.** A scorer is either the exercise scorer or the interview scorer; count workflows, not scores, so one workflow scored twice by the same person counts once.

**Discriminators.** `ivan` scored `terence` twice (exercise and interview) and `samuel` once — two workflows, not three. `quinn` scored `wendy` and `karen`. `hannah` scored only `doris`. `steve` sat on `terence`'s interview panel but scored nothing.

**Visibility.** V6.

**Tables (2 → L2).** `job_application_workflows` holds the scorer usernames; `employees` turns them into names.

## Verification SQL

```sql
SELECT e.preferred_name, count(*)::text AS workflows_scored FROM employees e JOIN job_application_workflows w ON e.username IN (w.exercise_scored_by, w.interview_scored_by) GROUP BY e.preferred_name ORDER BY count(*) DESC, e.preferred_name;
```

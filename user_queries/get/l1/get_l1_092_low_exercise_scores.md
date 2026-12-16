---
id: get_l1_092
category: GET
difficulty: L1
tables: [job_application_workflows]
feature: job_post
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which candidates scored under 70 on the take-home exercise?

## Expected API calls

1. `GET /job-applications/workflows`

## Ground truth

2 row(s). Ordered by `exercise_score`.

| username | exercise_score |
|---|---|
| karen | 52 |
| wendy | 68 |

## Reasoning

**Resolution path.** A numeric filter on `exercise_score`; unscored workflows are not below 70.

**Discriminators.** `terence` scored 74, just above the line. `gordon`, `tracy`, `alfred`, `candy` and `bruno` have no exercise score — a null is not a low score. `terence`'s interview score of 71 is a different column and must not be read as an exercise result.

**Visibility.** V6.

**Tables (1 → L1).** `job_application_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username, exercise_score::text FROM job_application_workflows WHERE exercise_score < 70 ORDER BY exercise_score;
```

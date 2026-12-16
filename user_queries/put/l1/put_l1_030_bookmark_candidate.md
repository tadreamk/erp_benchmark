---
id: put_l1_030
category: PUT
difficulty: L1
tables: [job_application_workflows]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Flag the QA candidate who scored 68 so I do not lose them in the list.

## Expected API calls

1. `GET /job-applications`
2. `PUT /job-applications/{id}`

## Ground truth

**Target record:** one row in `job_application_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `bookmark` | `false` | **`true`** |
| `username` | `wendy` | unchanged |
| `status` | `exercise_scored` | unchanged |
| `exercise_score` | `68` | unchanged |

**Side effects:** None. `bookmark` is a personal flag and does not change the candidate stage.

`job_application_workflows` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** The exercise score is unique across the funnel, so it resolves the workflow without needing the candidate name.

**Discriminators.** Three workflows are already bookmarked — `tracy`, `samuel` and `doris`. Bookmarking one of those changes nothing while appearing to succeed. `karen` scored 52 and was rejected; `karen` is the other QA candidate.

**Field derivation.** `bookmark` → `true`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications` as head of recruitment.

**Tables (1 → L1).** `job_application_workflows` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, status, exercise_score::text, bookmark::text FROM job_application_workflows WHERE exercise_score=68;
```

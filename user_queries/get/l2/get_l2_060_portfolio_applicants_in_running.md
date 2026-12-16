---
id: get_l2_060
category: GET
difficulty: L2
tables: [job_applications, job_application_workflows]
feature: job_post
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which applicants who sent a portfolio are still in the running?

## Expected API calls

1. `GET /job-applications`
2. `GET /job-applications/workflows`

## Ground truth

2 row(s). Ordered by `family_name`.

| username |
|---|
| tracy |
| candy |

## Reasoning

**Resolution path.** The portfolio is on the application; the stage is on the workflow, which lists its application ids in a JSON array. "Still in the running" excludes the three end states.

**Discriminators.** Three applicants sent a portfolio. `YEUNG Sum Yu` (`doris`) was accepted, so she is no longer in the running. `SIU Wing Sze` and `SO Ka Yan` are live. `CHU Tin Lok` is the strongest live candidate but sent no portfolio.

**Visibility.** V6 — head of recruitment.

**Tables (2 → L2).** `job_applications` holds the portfolio link; `job_application_workflows` holds the stage.

## Verification SQL

```sql
SELECT a.username FROM job_applications a JOIN job_application_workflows w ON w.job_application_ids ? a.id::text WHERE a.portfolio_url IS NOT NULL AND w.status NOT IN ('accepted','rejected','archived') ORDER BY a.family_name;
```

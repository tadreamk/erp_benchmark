---
id: get_l1_019
category: GET
difficulty: L1
tables: [job_application_workflows]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which candidates did we end up hiring?

## Expected API calls

1. `GET /job-applications`

## Ground truth

1 row(s). Ordered by `username`.

| username |
|---|
| doris |

## Reasoning

**Resolution path.** `accepted` is the terminal success status in `ApplicationStatusEnum`.

**Discriminators.** `interview_finished` is the closest miss — the process is over but no decision is recorded. `archived` rows also have a `final_decision_by` set, which makes them look decided; `bruno` withdrew and was archived, not hired, and `karen` is `rejected`.

**Visibility.** V7 in-domain — `hannah` holds `job-applications`.

**Tables (1 → L1).** `job_application_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM job_application_workflows WHERE status='accepted' ORDER BY username;
```

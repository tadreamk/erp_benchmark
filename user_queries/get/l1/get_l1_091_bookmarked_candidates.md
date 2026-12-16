---
id: get_l1_091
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

Which candidates have we bookmarked?

## Expected API calls

1. `GET /job-applications/workflows`

## Ground truth

3 row(s). Ordered by `username`.

| username |
|---|
| doris |
| samuel |
| tracy |

## Reasoning

**Resolution path.** `bookmark` is a boolean flag on the workflow.

**Discriminators.** Three workflows are bookmarked, at three different stages — `tracy` early, `samuel` mid-way and `doris` already accepted. An agent that assumes bookmarks only matter for live candidates drops `doris`. `terence` has the most complete record of the unbookmarked candidates and is the plausible wrong pick.

**Visibility.** V6 — `hannah` is head of recruitment.

**Tables (1 → L1).** `job_application_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM job_application_workflows WHERE bookmark ORDER BY username;
```

---
id: get_l1_060
category: GET
difficulty: L1
tables: [job_applications]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which applicants sent us a portfolio link?

## Expected API calls

1. `GET /job-applications`

## Ground truth

3 row(s). Ordered by `username`.

| username |
|---|
| candy |
| doris |
| tracy |

## Reasoning

**Resolution path.** A portfolio is the `portfolio_url` column; it is optional on the application form.

**Discriminators.** `linkedin_url` is a different optional link. `samuel`, `karen`, `alfred` and `gordon` gave only a LinkedIn profile, so an agent that treats any link as a portfolio returns seven rows instead of 3. `doris` has since been hired, but her application row still stands and still counts.

**Visibility.** V7 in-domain — `hannah` holds `job-applications`.

**Tables (1 → L1).** `job_applications` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM job_applications WHERE portfolio_url IS NOT NULL ORDER BY username;
```

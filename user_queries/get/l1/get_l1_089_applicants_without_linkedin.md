---
id: get_l1_089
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

Which applicants did not give us a LinkedIn profile?

## Expected API calls

1. `GET /job-applications`

## Ground truth

5 row(s). Ordered by `family_name`.

| username |
|---|
| bruno |
| wendy |
| tracy |
| candy |
| terence |

## Reasoning

**Resolution path.** A null check on `linkedin_url`.

**Discriminators.** `SIU Wing Sze` and `SO Ka Yan` sent a portfolio link instead — a different field, so they still belong in the answer. `YEUNG Sum Yu` sent both a portfolio and a LinkedIn profile and is excluded. The other four candidates with LinkedIn profiles (`LAM`, `POON`, `CHU`, `FUNG`) must not appear.

**Visibility.** V7 in-domain — `hannah` holds `job-applications`.

**Tables (1 → L1).** `job_applications` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM job_applications WHERE linkedin_url IS NULL ORDER BY family_name;
```

---
id: get_l1_088
category: GET
difficulty: L1
tables: [job_posts]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which of the roles we are advertising ask for four or more years of experience?

## Expected API calls

1. `GET /job-posts`

## Ground truth

1 row(s). Ordered by `experience_years` desc.

| title | experience_years |
|---|---|
| Senior Backend Engineer | 5 |

## Reasoning

**Resolution path.** Published posts only, with `experience_years` at least 4.

**Discriminators.** The `Financial Analyst` post asks for exactly four years but is `closed`, so it is not being advertised. The `Quality Assurance Engineer` asks for three. Only the `Senior Backend Engineer` (five years) qualifies.

**Visibility.** V7 in-domain.

**Tables (1 → L1).** `job_posts` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title, experience_years::text FROM job_posts WHERE status='published' AND experience_years >= 4 ORDER BY experience_years DESC;
```

---
id: get_l1_087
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

Which of the roles we are advertising stop taking applications in September?

## Expected API calls

1. `GET /job-posts`

## Ground truth

2 row(s). Ordered by `application_deadline`.

| title | application_deadline |
|---|---|
| Recruitment Associate (Contract) | 2026-09-15 |
| Senior Backend Engineer | 2026-09-30 |

## Reasoning

**Resolution path.** Published posts with a deadline inside September 2026.

**Discriminators.** The `Marketing Intern` closes on 31 August — one day short — and the `Quality Assurance Engineer` on 15 October. The `Financial Analyst` deadline is in March and the post is closed. Both September rows are live: `Recruitment Associate (Contract)` on the 15th and `Senior Backend Engineer` on the 30th.

**Visibility.** V7 in-domain.

**Tables (1 → L1).** `job_posts` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title, application_deadline::text FROM job_posts WHERE status='published' AND application_deadline BETWEEN DATE '2026-09-01' AND DATE '2026-09-30' ORDER BY application_deadline;
```

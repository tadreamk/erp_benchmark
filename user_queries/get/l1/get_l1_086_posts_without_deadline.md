---
id: get_l1_086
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

Do any of our job posts have no closing date for applications?

## Expected API calls

1. `GET /job-posts`

## Ground truth

1 row(s). Ordered by `title`.

| title |
|---|
| Part-time Bookkeeper |

## Reasoning

**Resolution path.** A null check on `application_deadline`.

**Discriminators.** Only the `Part-time Bookkeeper` draft has no deadline. The closed `Financial Analyst` post had a deadline (2026-03-31) that has passed — past is not missing. The `Marketing Intern` deadline of 2026-08-31 is the soonest live one, not an absent one.

**Visibility.** V7 in-domain — `hannah` holds `job-posts`.

**Tables (1 → L1).** `job_posts` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM job_posts WHERE application_deadline IS NULL AND is_active ORDER BY title;
```

---
id: get_l2_059
category: GET
difficulty: L2
tables: [job_posts, job_applications]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which of our job posts have not received a single application?

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`

## Ground truth

2 row(s). Ordered by `title`.

| title |
|---|
| Financial Analyst |
| Part-time Bookkeeper |

## Reasoning

**Resolution path.** An anti-join: posts with no application row.

**Discriminators.** Two posts have none: the `Part-time Bookkeeper` draft, which was never published, and the closed `Financial Analyst`. The `Marketing Intern` has a single application (`candy`) — few is not none. Restricting to open posts returns an empty list and misses both.

**Visibility.** V7 in-domain — `hannah` holds `job-posts` and `job-applications`.

**Tables (2 → L2).** `job_posts` gives every post; `job_applications` gives the applications that test the absence.

## Verification SQL

```sql
SELECT p.title FROM job_posts p LEFT JOIN job_applications a ON a.job_post_id=p.id WHERE a.id IS NULL AND p.is_active ORDER BY p.title;
```

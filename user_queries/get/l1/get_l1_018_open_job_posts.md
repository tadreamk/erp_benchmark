---
id: get_l1_018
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

What roles are we advertising at the moment?

## Expected API calls

1. `GET /job-posts`

## Ground truth

4 row(s). Ordered by `title`.

| title |
|---|
| Marketing Intern |
| Quality Assurance Engineer |
| Recruitment Associate (Contract) |
| Senior Backend Engineer |

## Reasoning

**Resolution path.** Only `published` posts are visible to candidates; `draft` and `closed` are not advertised.

**Discriminators.** `Part-time Bookkeeper` is a `draft` — written but never published, and the most likely wrong inclusion. `Financial Analyst` is `closed`, already filled. Both look like real vacancies in the table.

**Visibility.** V7 in-domain — `hannah` is head of recruitment and holds `job-posts`.

**Tables (1 → L1).** `job_posts` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM job_posts WHERE status='published' ORDER BY title;
```

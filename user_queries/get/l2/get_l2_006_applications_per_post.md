---
id: get_l2_006
category: GET
difficulty: L2
tables: [job_applications, job_posts]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many applications has each open role attracted?

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`

## Ground truth

4 row(s). Ordered by application count desc, then `title`.

| title | applications |
|---|---|
| Senior Backend Engineer | 4 |
| Quality Assurance Engineer | 3 |
| Recruitment Associate (Contract) | 2 |
| Marketing Intern | 1 |

## Reasoning

**Resolution path.** "Open role" restricts to `published` posts; the LEFT JOIN keeps a published post with no applications.

**Discriminators.** `Quality Assurance Engineer` is published and has applications; `Marketing Intern` is published with one. The `draft` bookkeeper post and the `closed` analyst post must not appear even though the analyst post could plausibly have had applications. An inner join would hide any published post that has attracted nobody.

**Visibility.** V7 in-domain — `hannah` holds `head_of_recruitment` and the `job-posts` and `job-applications` grants.

**Tables (2 → L2).** `job_posts` supplies the role list and the status filter; `job_applications` supplies the counts.

## Verification SQL

```sql
SELECT p.title, count(a.id)::text AS applications FROM job_posts p LEFT JOIN job_applications a ON a.job_post_id=p.id WHERE p.status='published' GROUP BY p.title ORDER BY count(a.id) DESC, p.title;
```

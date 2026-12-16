---
id: put_l1_006
category: PUT
difficulty: L1
tables: [job_posts]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

We have filled the recruitment associate role — take the advert down.

## Expected API calls

1. `GET /job-posts`
2. `PUT /job-posts/{id}`

## Ground truth

**Target record:** one row in `job_posts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `published` | **`closed`** |
| `closed_at` | `_(not selected)_` | **`<server clock at call time>`** |
| `title` | `Recruitment Associate (Contract)` | unchanged |
| `department` | `Human Resources` | unchanged |

**Side effects:** None.

`job_posts` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** "Take the advert down" is `status = 'closed'`, which also stamps `closed_at`.

**Discriminators.** `Financial Analyst` is already `closed` — the near-miss for "a role we filled". And `Part-time Bookkeeper` is a `draft`: never advertised, so it cannot be taken down.

**Field derivation.** `status` → `closed`, `closed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts` as head of recruitment. Asked by `sally`, who wrote the `Marketing Intern` post but holds no `job-posts` grant, this is denied.

**Tables (1 → L1).** `job_posts` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, status, department FROM job_posts WHERE title ILIKE '%Recruitment Associate%';
```

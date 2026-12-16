---
id: put_l1_058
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

We have had too few QA applicants — push the QA engineer advert's closing date back to 31 October.

## Expected API calls

1. `GET /job-posts`
2. `PUT /job-posts/{id}`

## Ground truth

**Target record:** one row in `job_posts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `application_deadline` | `2026-10-15` | **`2026-10-31`** |
| `title` | `Quality Assurance Engineer` | unchanged |
| `status` | `published` | unchanged |

**Side effects:** None.

`job_posts` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** The exact title resolves one published post with a 15 October deadline.

**Discriminators.** `Senior Backend Engineer` is the other IT-department post and closes on 30 September; extending it instead would keep the wrong advert open. The status must stay `published` — the request is about time, not about re-opening or closing anything.

**Field derivation.** `application_deadline` → `2026-10-31`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts`.

**Tables (1 → L1).** `job_posts` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, status, application_deadline::text FROM job_posts WHERE title='Quality Assurance Engineer';
```

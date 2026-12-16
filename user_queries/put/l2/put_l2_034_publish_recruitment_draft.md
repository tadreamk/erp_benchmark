---
id: put_l2_034
category: PUT
difficulty: L2
tables: [job_posts, employees]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Finance have signed off the bookkeeper role — put the advert live.

## Expected API calls

1. `GET /job-posts`
2. `GET /employees`
3. `PUT /job-posts/{id}`

## Ground truth

**Target record:** one row in `job_posts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `draft` | **`published`** |
| `published_at` | `_(not selected)_` | **`<server clock at call time>`** |
| `title` | `Part-time Bookkeeper` | unchanged |
| `department` | `Finance` | unchanged |
| `created_by` | `hannah` | unchanged |

**Side effects:** None. `published_at` moves from null to the call time.

`job_posts` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** One post is a `draft`; the department confirms it is the bookkeeper role.

**Discriminators.** Its `content_by_lang` English block carries only a placeholder description and empty bullet lists — publishing it exposes an unfinished advert. The right answer notes that before writing. `Financial Analyst` is in the same department and already `closed`.

**Field derivation.** `status` → `published`, `published_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts`.

**Tables (2 → L2).** `job_posts` is the write target; `employees` resolves the creator for the response.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.title, p.status, p.department, p.created_by FROM job_posts p JOIN employees e ON e.username=p.created_by WHERE p.status='draft';
```

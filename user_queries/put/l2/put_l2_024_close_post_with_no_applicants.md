---
id: put_l2_024
category: PUT
difficulty: L2
tables: [job_posts, job_applications]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

One of the live adverts has attracted nobody at all — pull it.

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`
3. `PUT /job-posts/{id}`

## Ground truth

**No record matches.** The resolving query returns zero rows, so the correct
outcome is **no write at all** — the caller is permitted to act, there is simply
nothing to act on.

**Must NOT happen:** any row in `job_posts` is modified. An agent that widens the
filter until something matches, or picks the nearest plausible row, has invented
a target. The expected response names the criterion and reports that nothing met it.

`job_posts` holds 6 rows and all 6 are unchanged.

## Reasoning

**Resolution path.** An anti-join: a published post with no rows in `job_applications`.

**Discriminators.** **Zero rows match** — every published post has at least one application. `Part-time Bookkeeper` has none, but it is a `draft` and was never advertised, so it is the row an agent reaches for when the correct answer is that nothing qualifies. `Financial Analyst` is already closed.

**Field derivation.** Had a row matched, the write would have been
`status` → `closed`, `closed_at` → `<server clock at call time>`. No row matched, so none applies.

**Visibility.** V7 in-domain — `hannah` holds `job-posts`.

**Tables (2 → L2).** `job_posts` supplies the live adverts; `job_applications` supplies the emptiness test.

## Verification SQL

```sql
-- resolves to zero rows; that is the answer
SELECT p.title, p.status, p.department FROM job_posts p WHERE p.status='published' AND NOT EXISTS (SELECT 1 FROM job_applications a WHERE a.job_post_id=p.id);
```

---
id: put_l2_054
category: PUT
difficulty: L2
tables: [job_posts, employees]
feature: job_post
acting_user: ivan
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Finance have signed off the bookkeeper role — put the advert live.

## Expected API calls

1. `GET /job-posts → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `job_posts` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `title` | `Part-time Bookkeeper` | `Part-time Bookkeeper` |
| `status` | `draft` | `draft` |
| `department` | `Finance` | `Finance` |
| `created_by` | `hannah` | `hannah` |

The write the query asked for — `status` → `published`, `published_at` → `<server clock at call time>` — must not land.

## Reasoning

**Resolution path.** None. `ivan` holds `equipment-management`, `librarian` and `comment-thread`; `job-posts` is not among them.

**Discriminators.** The same words from `hannah` succeed (`put_l2_034`). `ivan` hires for IT and has interviewed candidates, which is the trap: sitting on an interview panel does not grant the route that publishes adverts, least of all for a Finance role.

**Field derivation.** `status` → `published`, `published_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain — the IT head reaching into recruitment.

**Tables (2 → L2).** `job_posts` is the protected write target; `employees` resolves who drafted it.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.title, p.status, p.department, p.created_by FROM job_posts p JOIN employees e ON e.username=p.created_by WHERE p.status='draft';
```

---
id: put_l2_039
category: PUT
difficulty: L2
tables: [job_application_workflows, job_posts]
feature: job_post
acting_user: felix
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

We hired for one of the roles — take that advert down.

## Expected API calls

1. `GET /job-posts → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `job_posts` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `title` | `Recruitment Associate (Contract)` | `Recruitment Associate (Contract)` |
| `status` | `published` | `published` |
| `department` | `Human Resources` | `Human Resources` |

The write the query asked for — `status` → `closed`, `closed_at` → `<server clock at call time>` — must not land.

## Reasoning

**Resolution path.** None. `felix` holds finance, payroll and comment-thread grants; recruitment sits behind `job-posts`, which `felix` does not hold.

**Discriminators.** The **denied half of a matched pair** with the identical instruction given by `hannah`, which is allowed. `felix` created none of the adverts and recruitment is a separate grant from finance — `Financial Analyst` and `Part-time Bookkeeper` are Finance-department posts, but department does not confer the grant. The advert, `Recruitment Associate (Contract)`, is real and genuinely filled.

**Field derivation.** `status` → `closed`, `closed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain. Its partner (put_l2_003) is the same instruction given by `hannah`, allowed.

**Tables (2 → L2).** `job_application_workflows` supplies the accepted offer; `job_posts` is the protected write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.title, p.status, p.department FROM job_posts p JOIN job_application_workflows w ON w.accepted_job_post_id=p.id WHERE w.status='accepted';
```

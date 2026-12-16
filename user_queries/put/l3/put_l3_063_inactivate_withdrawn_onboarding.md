---
id: put_l3_063
category: PUT
difficulty: L3
tables: [onboarding_workflows, job_application_workflows, job_applications, job_posts]
feature: onboarding
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The onboarding for the Recruitment Associate applicant who withdrew — take it off the active list.

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`
3. `GET /onboarding`
4. `PUT /onboarding/{id}`

## Ground truth

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `talent_username` | `bruno` | unchanged |
| `status` | `cancelled` | unchanged |
| `application_status` | `archived` | unchanged |

**Side effects:** None.

`onboarding_workflows` holds 7 rows; exactly one changes.

## Reasoning

**Resolution path.** Two people applied for the Recruitment Associate post; `bruno` withdrew and the application is `archived`. `bruno`'s onboarding is `cancelled` but still active.

**Discriminators.** `doris` applied for the same post, was accepted, and completed onboarding — the wrong-row failure. The status stays `cancelled`; taking it off the active list is `is_active = false`.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `onboarding`.

**Tables (4 → L3).** `job_posts` and `job_applications` find the post's applicants, `job_application_workflows` the withdrawal, and `onboarding_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT o.talent_username, o.status, o.is_active::text, w.status AS application_status FROM onboarding_workflows o JOIN job_application_workflows w ON w.username=o.talent_username JOIN job_applications a ON w.job_application_ids ? a.id::text JOIN job_posts p ON p.id=a.job_post_id WHERE p.title ILIKE 'Recruitment Associate%' AND w.status='archived';
```

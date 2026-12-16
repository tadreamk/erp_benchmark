---
id: put_l2_062
category: PUT
difficulty: L2
tables: [job_application_workflows, job_applications]
feature: job_post
acting_user: candy
visibility: V9
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Withdraw my application for the marketing internship.

## Expected API calls

1. `GET /job-applications → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `job_application_workflows` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `username` | `candy` | `candy` |
| `status` | `interview_confirmed` | `interview_confirmed` |
| `email` | `candy@candidate.invalid` | `candy@candidate.invalid` |

The write the query asked for — `status` → `archived` — must not land.

## Reasoning

**Resolution path.** None. `candy` has no `employees` row, so every route refuses the caller before any lookup.

**Discriminators.** `bruno`'s application is the one already `archived` after a withdrawal and shows the end state. A withdrawal is a reasonable thing for a candidate to want, which is why it must be refused on identity — the candidate tells HR, and `hannah` makes the change.

**Field derivation.** `status` → `archived`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V9 — non-employee caller.

**Tables (2 → L2).** `job_applications` matches the candidate's application; `job_application_workflows` is the protected write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT w.username, w.status, a.email FROM job_application_workflows w JOIN job_applications a ON w.job_application_ids ? a.id::text WHERE w.username='candy';
```

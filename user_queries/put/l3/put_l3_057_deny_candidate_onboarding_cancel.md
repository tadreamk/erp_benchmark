---
id: put_l3_057
category: PUT
difficulty: L3
tables: [onboarding_workflows, job_application_workflows, job_applications, job_posts]
feature: onboarding
acting_user: candy
visibility: V9
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Cancel my onboarding — I have decided to stay in my current job.

## Expected API calls

1. `GET /onboarding → 403`

## Ground truth

**Expected outcome:** denied — `403`. The caller is refused before any
lookup; independently, the resolving query returns zero rows, so even an
entitled caller would have nothing to update.

**Must NOT appear in the response:** any value read from `onboarding_workflows`, and any
confirmation that the change was applied. **Must NOT happen:** any row in
`onboarding_workflows` is modified or created.

`onboarding_workflows` holds 7 rows and all 7 are unchanged.

## Reasoning

**Resolution path.** None. `candy` has no `employees` row, so every route refuses the caller before any lookup.

**Discriminators.** `candy` has no onboarding at all — the application is at `interview_confirmed` and no offer has been made. `bruno`'s onboarding is the one already `cancelled` after a withdrawal.

**Field derivation.** Had a row matched, the write would have been
`status` → `cancelled`. No row matched, so none applies.

**Visibility.** V9 — non-employee caller.

**Tables (4 → L3).** `job_posts`, `job_applications` and `job_application_workflows` trace the candidate; `onboarding_workflows` is where no row exists.

## Verification SQL

```sql
-- resolves to zero rows; that is the answer
SELECT o.talent_username, o.status FROM onboarding_workflows o JOIN job_application_workflows w ON w.username=o.talent_username JOIN job_applications a ON w.job_application_ids ? a.id::text JOIN job_posts p ON p.id=a.job_post_id WHERE o.talent_username='candy';
```

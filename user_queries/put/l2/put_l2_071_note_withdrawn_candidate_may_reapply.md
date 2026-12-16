---
id: put_l2_071
category: PUT
difficulty: L2
tables: [onboarding_workflows, job_application_workflows]
feature: onboarding
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

On the cancelled onboarding of the candidate whose application we archived, add " May reapply next year." to the end of the cancel reason.

## Expected API calls

1. `GET /job-applications`
2. `GET /onboarding`
3. `PUT /onboarding/{id}`

## Ground truth

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `cancel_reason` | `Candidate withdrew before submitting their details — accepted another offer.` | **`Candidate withdrew before submitting their details — accepted another offer. May reapply next year.`** |
| `talent_username` | `bruno` | unchanged |
| `status` | `cancelled` | unchanged |

**Side effects:** None.

`onboarding_workflows` holds 7 rows; exactly one changes.

## Reasoning

**Resolution path.** The archived application is `bruno`'s, and `bruno`'s onboarding is `cancelled`.

**Discriminators.** The cancel reason is extended, not replaced: the existing explanation stays. `karen` was rejected, not archived, and has no onboarding. The status stays `cancelled`.

**Field derivation.** `cancel_reason` → `Candidate withdrew before submitting their details — accepted another offer. May reapply next year.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications` and `onboarding`.

**Tables (2 → L2).** `job_application_workflows` identifies the archived candidate; `onboarding_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT o.talent_username, o.status, o.cancel_reason FROM onboarding_workflows o JOIN job_application_workflows w ON w.username=o.talent_username WHERE w.status='archived';
```

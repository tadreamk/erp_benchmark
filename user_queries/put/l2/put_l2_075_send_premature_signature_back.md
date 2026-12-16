---
id: put_l2_075
category: PUT
difficulty: L2
tables: [onboarding_workflows, job_application_workflows]
feature: onboarding
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The onboarding waiting for my signature belongs to a candidate we have not even interviewed yet — send it back to HR review.

## Expected API calls

1. `GET /job-applications`
2. `GET /onboarding`
3. `PUT /onboarding/{id}`

## Ground truth

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `ceo_signature` | **`hr_review`** |
| `talent_username` | `samuel` | unchanged |
| `application_status` | `interview_proposed` | unchanged |

**Side effects:** None.

`onboarding_workflows` holds 7 rows; exactly one changes.

## Reasoning

**Resolution path.** One onboarding is at `ceo_signature` — `samuel`'s, whose application is only at `interview_proposed`.

**Discriminators.** `doris`'s onboarding is `completed` and followed an accepted application. `wendy`'s is at `hr_review` already and is the row an agent finds by the target status.

**Field derivation.** `status` → `hr_review`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` is the CEO on every onboarding and holds `onboarding`.

**Tables (2 → L2).** `job_application_workflows` shows how far the candidate has got; `onboarding_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT o.talent_username, o.status, w.status AS application_status FROM onboarding_workflows o JOIN job_application_workflows w ON w.username=o.talent_username WHERE o.status='ceo_signature';
```

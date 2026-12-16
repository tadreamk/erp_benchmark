---
id: put_l2_051
category: PUT
difficulty: L2
tables: [job_application_workflows, onboarding_workflows]
feature: onboarding
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The QA candidate whose exercise scored 68 has cleared HR review on their onboarding — send it on to Charles for signature.

## Expected API calls

1. `GET /job-applications`
2. `GET /onboarding`
3. `PUT /onboarding/{id}`

## Ground truth

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `hr_review` | **`ceo_signature`** |
| `talent_username` | `wendy` | unchanged |
| `exercise_score` | `68` | unchanged |

**Side effects:** None. `sent_to_ceo_at` already carries the earlier template confirmation and is not restamped.

`onboarding_workflows` holds 7 rows; exactly one changes.

## Reasoning

**Resolution path.** The exercise score is unique across the funnel and resolves `wendy`; `wendy`'s onboarding is matched by the talent username and sits at `hr_review`.

**Discriminators.** `karen`, the other QA candidate, scored 52, was rejected and has no onboarding at all. `samuel` scored 85 and his onboarding is **already** at `ceo_signature` — the row an agent lands on if it searches by the target stage. `alfred`'s QA onboarding is still at `talent_input` and has not been through HR review.

**Field derivation.** `status` → `ceo_signature`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications` and `onboarding`, and is the HR handler on the workflow.

**Tables (2 → L2).** `job_application_workflows` resolves the candidate from the score; `onboarding_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT w.talent_username, w.status::text, j.exercise_score::text FROM onboarding_workflows w JOIN job_application_workflows j ON j.username=w.talent_username WHERE j.exercise_score=68;
```

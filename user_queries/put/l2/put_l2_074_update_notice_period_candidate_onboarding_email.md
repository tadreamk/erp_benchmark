---
id: put_l2_074
category: PUT
difficulty: L2
tables: [onboarding_workflows, job_applications]
feature: onboarding
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The backend applicant who is on four weeks' notice has a new email, tracy.siu@candidate.invalid — update it on their onboarding.

## Expected API calls

1. `GET /job-applications`
2. `GET /onboarding`
3. `PUT /onboarding/{id}`

## Ground truth

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `talent_email` | `tracy@candidate.invalid` | **`tracy.siu@candidate.invalid`** |
| `talent_username` | `tracy` | unchanged |
| `status` | `ceo_confirmation` | unchanged |
| `additional_info` | `Available at four weeks notice.` | unchanged |

**Side effects:** None.

`onboarding_workflows` holds 7 rows; exactly one changes.

## Reasoning

**Resolution path.** The four-week notice period is in `tracy`'s application; `tracy`'s onboarding sits at `ceo_confirmation`.

**Discriminators.** `doris` is the other applicant with a notice note, "available immediately". The email on the application itself is a different record and the request names the onboarding.

**Field derivation.** `talent_email` → `tracy.siu@candidate.invalid`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications` and `onboarding`.

**Tables (2 → L2).** `job_applications` resolves the notice period to a person; `onboarding_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT o.talent_username, o.talent_email, o.status, a.additional_info FROM onboarding_workflows o JOIN job_applications a ON a.username=o.talent_username WHERE a.additional_info ILIKE '%four weeks%';
```

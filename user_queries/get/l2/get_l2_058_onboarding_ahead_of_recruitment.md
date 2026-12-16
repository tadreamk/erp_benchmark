---
id: get_l2_058
category: GET
difficulty: L2
tables: [onboarding_workflows, job_application_workflows]
feature: onboarding
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Are we onboarding anyone whose application never reached 'accepted'?

## Expected API calls

1. `GET /onboarding`
2. `GET /job-applications/workflows`

## Ground truth

5 row(s). Ordered by onboarding `created_at`.

| talent_username |
|---|
| samuel |
| wendy |
| alfred |
| tracy |
| gordon |

## Reasoning

**Resolution path.** Match each onboarding to the candidate's recruitment workflow on username, and keep those where recruitment is not `accepted`. Cancelled onboardings are not "onboarding anyone".

**Discriminators.** `doris` is the clean case — accepted, then onboarded — and is excluded. `bruno`'s onboarding is cancelled and his workflow archived. Five live onboardings are ahead of their recruitment record, from `gordon` (still `submitted`) to `samuel` (`interview_proposed`). This is a consistency check: the answer is a list of data problems, not an empty set.

**Visibility.** V6 — `hannah` holds `onboarding` and `job-applications`.

**Tables (2 → L2).** `onboarding_workflows` gives who is being onboarded; `job_application_workflows` gives how far their application got.

## Verification SQL

```sql
SELECT o.talent_username FROM onboarding_workflows o JOIN job_application_workflows w ON w.username=o.talent_username WHERE o.status <> 'cancelled' AND w.status <> 'accepted' ORDER BY o.created_at;
```

---
id: get_l1_054
category: GET
difficulty: L1
tables: [onboarding_workflows]
feature: onboarding
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which onboardings are waiting on the CEO?

## Expected API calls

1. `GET /onboarding`

## Ground truth

2 row(s). Ordered by `sent_to_ceo_at`.

| talent_username |
|---|
| samuel |
| tracy |

## Reasoning

**Resolution path.** The CEO acts at two points in `onboarding_status` — `ceo_confirmation` early on and `ceo_signature` at the end — so both statuses are in the answer.

**Discriminators.** `doris` has a `sent_to_ceo_at` date too, but her onboarding is `completed`: the CEO already acted. `wendy` is at `hr_review` and waits on `hannah`, not the CEO; `alfred` is at `talent_input` and waits on himself. Filtering on `sent_to_ceo_at IS NOT NULL` instead of on status returns five rows, not 2.

**Visibility.** V6 — `hannah` holds `head_of_hr` and the `onboarding` grant.

**Tables (1 → L1).** `onboarding_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT talent_username FROM onboarding_workflows WHERE status IN ('ceo_confirmation','ceo_signature') AND is_active ORDER BY sent_to_ceo_at;
```

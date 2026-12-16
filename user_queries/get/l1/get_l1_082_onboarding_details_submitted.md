---
id: get_l1_082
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

Which new hires have already sent us their onboarding details?

## Expected API calls

1. `GET /onboarding`

## Ground truth

3 row(s). Ordered by `talent_submitted_at`.

| talent_username |
|---|
| doris |
| samuel |
| wendy |

## Reasoning

**Resolution path.** The talent's submission is `talent_submitted_at`; status alone does not say it, because several statuses come after it.

**Discriminators.** `alfred` is at `talent_input` — he has been asked but has not submitted — and is the nearest miss for an agent that matches on status names. `tracy` and `gordon` are earlier still. `bruno` cancelled before submitting anything. `doris` submitted and is now `completed`, so she belongs in the answer even though her onboarding is over.

**Visibility.** V6 — `hannah` holds `head_of_hr` and `onboarding`.

**Tables (1 → L1).** `onboarding_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT talent_username FROM onboarding_workflows WHERE talent_submitted_at IS NOT NULL AND is_active ORDER BY talent_submitted_at;
```

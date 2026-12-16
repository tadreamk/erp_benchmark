---
id: get_l1_100
category: GET
difficulty: L1
tables: [notifications]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What notifications has the recruitment pipeline sent out?

## Expected API calls

1. `GET /notification-settings/notifications`

## Ground truth

3 row(s). Ordered by `created_at`.

| title |
|---|
| Exercise scored |
| Interview confirmed |
| New job application |

## Reasoning

**Resolution path.** Recruitment notifications are the ones whose `entity_type` is `job_application_workflow`.

**Discriminators.** The two onboarding notifications (`Onboarding cancelled`, `Onboarding confirmed`) follow on from recruitment but hang off `onboarding_workflow`, so they are excluded. The three recruitment rows are one each of submitted, exercise scored and interview confirmed.

**Visibility.** V6 — `charles` holds `notification-settings`.

**Tables (1 → L1).** `notifications` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM notifications WHERE entity_type='job_application_workflow' ORDER BY created_at;
```

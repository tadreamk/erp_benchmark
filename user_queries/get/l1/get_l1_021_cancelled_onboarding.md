---
id: get_l1_021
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

Did any onboarding get cancelled, and what reason was given?

## Expected API calls

1. `GET /onboarding`

## Ground truth

1 row(s). Ordered by `talent_username`.

| talent_username | status | cancel_reason |
|---|---|---|
| bruno | cancelled | Candidate withdrew before submitting their details — accepted another offer. |

## Reasoning

**Resolution path.** `cancelled` is one of seven `onboarding_status` members and the only one carrying a `cancel_reason`.

**Discriminators.** The six other workflows sit at various mid-flow stages. `gordon`'s `template_selection` row is the nearest miss — it has made no progress at all and could be mistaken for abandoned, but it is live.

**Visibility.** V6 — `hannah` holds `head_of_hr` and the `onboarding` grant.

**Tables (1 → L1).** `onboarding_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT talent_username, status, cancel_reason FROM onboarding_workflows WHERE status='cancelled' ORDER BY talent_username;
```

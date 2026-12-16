---
id: get_l1_083
category: GET
difficulty: L1
tables: [onboarding_workflows]
feature: onboarding
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which onboardings have been sent to me at some point but are still not finished?

## Expected API calls

1. `GET /onboarding`

## Ground truth

4 row(s). Ordered by `sent_to_ceo_at`.

| talent_username |
|---|
| samuel |
| wendy |
| alfred |
| tracy |

## Reasoning

**Resolution path.** "Sent to me" is `sent_to_ceo_at` being set — the CEO is `charles` on every row. "Not finished" excludes `completed` and `cancelled`.

**Discriminators.** `doris` was sent to the CEO and is `completed`, so she drops out. `gordon` is at `template_selection` and has never reached the CEO. The four remaining rows sit at four different stages — only `tracy` is waiting on the CEO right now, so an agent that filters on `ceo_confirmation` answers a narrower question.

**Visibility.** V6 — full visibility.

**Tables (1 → L1).** `onboarding_workflows` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT talent_username FROM onboarding_workflows WHERE sent_to_ceo_at IS NOT NULL AND status NOT IN ('completed','cancelled') ORDER BY sent_to_ceo_at;
```

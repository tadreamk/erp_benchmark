---
id: put_l1_101
category: PUT
difficulty: L1
tables: [onboarding_workflows]
feature: onboarding
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I have picked the template for Gordon's onboarding — send it to Charles to confirm.

## Expected API calls

1. `GET /onboarding`
2. `PUT /onboarding/{id}`

## Ground truth

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `template_selection` | **`ceo_confirmation`** |
| `talent_username` | `gordon` | unchanged |
| `sent_to_ceo_at` | `NULL` | unchanged |

**Side effects:** None.

`onboarding_workflows` holds 7 rows; exactly one changes.

## Reasoning

**Resolution path.** `gordon` has one onboarding, at `template_selection`; the next step is `ceo_confirmation`.

**Discriminators.** `tracy`'s onboarding is already at `ceo_confirmation` and is the row an agent finds by the target status. `gordon` has only just applied, so the onboarding is early — but the request is about this step, not about the hiring decision.

**Field derivation.** `status` → `ceo_confirmation`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `onboarding` and is the HR handler on the workflow.

**Tables (1 → L1).** `onboarding_workflows` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT talent_username, status, coalesce(sent_to_ceo_at::text,'NULL') AS sent_to_ceo_at FROM onboarding_workflows WHERE talent_username='gordon';
```

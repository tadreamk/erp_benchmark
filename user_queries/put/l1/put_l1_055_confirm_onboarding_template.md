---
id: put_l1_055
category: PUT
difficulty: L1
tables: [onboarding_workflows]
feature: onboarding
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I am happy with the template picked for Tracy's onboarding — send it on to her for her details.

## Expected API calls

1. `GET /onboarding`
2. `PUT /onboarding/{id}`

## Ground truth

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `ceo_confirmation` | **`talent_input`** |
| `talent_username` | `tracy` | unchanged |
| `ceo_username` | `charles` | unchanged |

**Side effects:** None.

`onboarding_workflows` holds 7 rows; exactly one changes.

## Reasoning

**Resolution path.** The talent username resolves one workflow at `ceo_confirmation`; the CEO's confirmation moves it to `talent_input`.

**Discriminators.** `gordon`'s onboarding is at `template_selection`, a step earlier — confirming it would approve a template nobody has chosen yet. `alfred` is already at `talent_input`, the state being asked for, and is the near-miss if the agent matches on the target status.

**Field derivation.** `status` → `talent_input`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` is the CEO named on every workflow and holds `onboarding`.

**Tables (1 → L1).** `onboarding_workflows` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT talent_username, status::text, ceo_username FROM onboarding_workflows WHERE talent_username='tracy';
```

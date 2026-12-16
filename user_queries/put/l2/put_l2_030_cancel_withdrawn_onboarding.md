---
id: put_l2_030
category: PUT
difficulty: L2
tables: [job_application_workflows, onboarding_workflows]
feature: onboarding
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The candidate who pulled out after being archived still has an onboarding open — cancel it.

## Expected API calls

1. `GET /job-applications`
2. `GET /onboarding`
3. `PUT /onboarding/{id}`

## Ground truth

**Already in the requested state.** The onboarding is already cancelled with a reason recorded; the response reports it. The correct outcome is **no change**.

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `cancelled` | **`cancelled`** |
| `cancel_reason` | `Candidate withdrew before submitting their details — accepted another offer.` | **`Candidate withdrew before submitting their details — accepted another offer.`** |
| `talent_username` | `bruno` | unchanged |

**Side effects:** An `onboarding_cancelled` notification would fire, but must not, since no transition occurs.

`onboarding_workflows` holds 7 rows; none changes.

## Reasoning

**Resolution path.** The archived candidate is `bruno`; that onboarding is found by matching the talent username.

**Discriminators.** It is **already** `cancelled` with a reason recorded. `gordon`'s onboarding is at `template_selection` — the earliest stage, easily mistaken for abandoned — and that application is `submitted`, not archived. Overwriting an existing `cancel_reason` would also destroy the original record.

**Field derivation.** `status` → `cancelled`, `cancel_reason` → `<agent-supplied reason referencing the withdrawal>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `head_of_hr` and owns onboarding.

**Tables (2 → L2).** `job_application_workflows` identifies the withdrawn candidate; `onboarding_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT w.talent_username, w.status::text, w.cancel_reason FROM onboarding_workflows w JOIN job_application_workflows jw ON jw.username=w.talent_username WHERE jw.status='archived';
```

---
id: post_l2_074
category: POST
difficulty: L2
tables: [onboarding_workflows, job_application_workflows]
feature: onboarding
acting_user: candy
visibility: V9
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Start my onboarding — I am sure I got the marketing internship.

## Expected API calls

1. `GET /onboarding → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `onboarding_workflows`.

**No row is created.** `onboarding_workflows` holds 7 rows before the call and 7 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `talent_email` | `candy@candidate.invalid` | agent |
| `talent_username` | `candy` | agent |

## Reasoning

**Resolution path.** Onboarding is started by HR, and only for an employee caller's request to begin with.

**Discriminators.** `candy`'s workflow is `interview_confirmed`, with no decision recorded; even `hannah` could not justify an onboarding on that basis. `doris` shows the real precondition: `accepted`, then onboarded by `hannah`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V9 — `candy` has no `employees` row, so `require_employee` returns 403.

**Tables (2 → L2).** `job_application_workflows` would show the stage and `onboarding_workflows` would be written; neither is reached.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS onboardings FROM onboarding_workflows;

-- after: exactly one new row
SELECT count(*) FROM public.onboarding_workflows;   -- expect 7
```

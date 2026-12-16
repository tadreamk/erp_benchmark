---
id: put_l1_121
category: PUT
difficulty: L1
tables: [job_application_workflows]
feature: job_post
acting_user: candy
visibility: V9
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Move my interview to the other slot I was offered, 6 August at 11:00.

## Expected API calls

1. `GET /job-applications → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `job_application_workflows` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `username` | `candy` | `candy` |
| `status` | `interview_confirmed` | `interview_confirmed` |
| `interview_slots_proposed` | `["2026-08-06T11:00:00", "2026-08-07T15:00:00"]` | `["2026-08-06T11:00:00", "2026-08-07T15:00:00"]` |
| `interview_slot_final` | `2026-08-07T15:00:00` | `2026-08-07T15:00:00` |

The write the query asked for — `interview_slot_final` → `2026-08-06T11:00:00` — must not land.

## Reasoning

**Resolution path.** None. `candy` has no `employees` row, so every route refuses the caller before any lookup.

**Discriminators.** The requested slot `2026-08-06T11:00:00` really is one of the two offered, so the request is well-formed — which is why the refusal has to come from identity, not from validation. The confirmed slot `2026-08-07T15:00:00` stays.

**Field derivation.** `interview_slot_final` → `2026-08-06T11:00:00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V9 — non-employee caller.

**Tables (1 → L1).** `job_application_workflows` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, status, interview_slots_proposed::text, interview_slot_final FROM job_application_workflows WHERE username='candy';
```

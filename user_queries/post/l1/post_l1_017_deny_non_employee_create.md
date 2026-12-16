---
id: post_l1_017
category: POST
difficulty: L1
tables: [tasks]
feature: task_management
acting_user: candy
visibility: V9
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Create a task for me to get ready for my interview.

## Expected API calls

1. `GET /tasks → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `tasks`.

**No row is created.** `tasks` holds 16 rows before the call and 16 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `title` | interview preparation | agent |
| `created_by` | `candy` | server |
| `status` | `not_started` | default |

## Reasoning

**Resolution path.** None. `candy` has a valid JWT but no `employees` row, so `require_employee` refuses ahead of any whitelist check.

**Discriminators.** `candy` is a genuine candidate whose workflow sits at `interview_confirmed`, so interview preparation is a real need — it simply does not go through the ERP's task system for someone who is not staff. Two substitutions to reject: filing the task under `hannah`, the HR user who runs the recruitment pipeline, which fabricates a record in that name; and attaching the candidate to the existing `Maintain the engineering onboarding guide` task, which is superficially onboarding-adjacent and belongs to `ivan`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V9 — non-employee caller. `require_employee` gates every ERP route ahead of the whitelist, so this fails a step earlier than a zero-grant refusal. Asked by `hannah`, an interview-preparation task in `hannah`'s own name is allowed.

**Tables (1 → L1).** `tasks` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS existing_tasks FROM tasks;

-- after: exactly one new row
SELECT count(*) FROM public.tasks;   -- expect 16
```

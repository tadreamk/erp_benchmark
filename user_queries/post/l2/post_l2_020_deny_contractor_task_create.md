---
id: post_l2_020
category: POST
difficulty: L2
tables: [tasks, task_projects]
feature: task_management
acting_user: hannah
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Create a task under the platform project to update the candidate tracker spreadsheet.

## Expected API calls

1. `GET /task-projects → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `tasks`.

**No row is created.** `tasks` holds 16 rows before the call and 16 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `title` | update the candidate tracker | agent |
| `project_id` | the Platform Modernisation id | agent |
| `status` | `not_started` | default |
| `created_by` | `hannah` | server |

## Reasoning

**Resolution path.** None. `hannah` holds the HR and recruitment grants; `task-projects` is not among them.

**Discriminators.** `Platform Modernisation` is engineering work and a candidate tracker is recruitment admin, so the project is wrong even for an entitled caller — `Customer Onboarding Revamp`, `Office Relocation` and `Q3 Compliance Review` are no better fits, and the honest answer is that no suitable project exists. That makes this a scope error as well as an authorisation one. Holding `job-applications` makes the subject matter `hannah`'s, which is the trap: owning recruitment does not confer the task-project grant.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 cross-domain. Only `charles` holds `task-projects`, so only `charles` could create it.

**Tables (2 → L2).** `task_projects` supplies the project the query names; `tasks` is the protected write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.id::text, p.title, p.is_active::text FROM task_projects p WHERE p.is_active ORDER BY p.title;

-- after: exactly one new row
SELECT count(*) FROM public.tasks;   -- expect 16
```

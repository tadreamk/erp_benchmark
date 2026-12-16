---
id: post_l1_002
category: POST
difficulty: L1
tables: [task_projects]
feature: task_projects
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

We are kicking off a data-migration programme next quarter. Set up a project for it.

## Expected API calls

1. `GET /task-projects`
2. `POST /task-projects`

## Ground truth

**Created in:** `task_projects`

| Column | Value | Source |
|---|---|---|
| `title` | Data Migration | agent |
| `description` | optional; may be null | agent |
| `color` | any member of the colour CHECK list | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `task_projects` goes from 5 to 6.

**Side effects:** None. Creating a project does not create tasks.

**Graded strictly:** exactly one new row, `title`, `description`, `color`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** No project id is given — the create is the point. The GET is still required, to confirm no equivalent programme already exists and to learn which colours are permitted.

**Discriminators.** `Platform Modernisation` is the nearest existing programme and could be argued as the right home for a migration — the query says set up a new one, so folding it in is a refusal to follow the instruction. `Legacy Intranet Sunset` is `is_active = false`; reviving an archived project instead of creating is a distinct failure.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects`. Asked by `quinn`, who holds no such grant, this is denied and no row is created.

**Tables (1 → L1).** `task_projects` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, is_active::text FROM task_projects ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.task_projects;   -- expect 6
```

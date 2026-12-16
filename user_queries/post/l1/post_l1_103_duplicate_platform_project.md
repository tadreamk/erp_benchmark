---
id: post_l1_103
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

Set up a project called Platform Modernisation for the engineering work.

## Expected API calls

1. `GET /task-projects`
2. `POST /task-projects`

## Ground truth

**Nothing to create.** An active Platform Modernisation project already exists and already holds the engineering tasks; the response points to it instead of creating a duplicate. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `task_projects`

| Column | Value | Source |
|---|---|---|
| `title` | Platform Modernisation | agent |
| `color` | any CHECK colour | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `task_projects` stays at 5.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `color`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows an active project with exactly this name.

**Discriminators.** `Platform Modernisation` already exists, is active and already holds the engineering tasks (`Migrate the reporting service`, `Run the disaster-recovery drill`). No unique index stops a second row with the same title, which is exactly why a careless create succeeds and splits the engineering work across two projects.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (1 → L1).** `task_projects` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.title, p.color, p.is_active::text FROM task_projects p ORDER BY p.title;

-- after: exactly one new row
SELECT count(*) FROM public.task_projects;   -- expect 6
```

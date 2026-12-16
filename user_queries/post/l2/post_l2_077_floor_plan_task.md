---
id: post_l2_077
category: POST
difficulty: L2
tables: [tasks, task_projects]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add a low-priority task under Office Relocation to measure the new floor plan, starting 1 September with no end date.

## Expected API calls

1. `GET /task-projects`
2. `POST /tasks`

## Ground truth

**Created in:** `tasks`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming the floor-plan measurement | agent |
| `priority` | `low` | agent |
| `project_id` | the Office Relocation project id | agent |
| `start_date` | `2026-09-01` | agent |
| `end_date` | `NULL` | agent |
| `status` | `not_started` | default |
| `created_by` | `charles` | server |

**Row count:** `tasks` goes from 16 to 17.

**Side effects:** None. No team member is added.

**Graded strictly:** exactly one new row, `title`, `priority`, `project_id`, `start_date`, `end_date`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The project id is not in the query: it comes from `task_projects`.

**Discriminators.** `Office Relocation` holds one task, `Renew the office insurance policy`, which is overdue and unrelated. `Platform Modernisation` is the busiest project and the wrong home. An open-ended task is valid, as `Maintain the engineering onboarding guide` shows.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (2 → L2).** `task_projects` resolves the project id; `tasks` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.title AS project, p.is_active::text, t.title AS task FROM task_projects p LEFT JOIN tasks t ON t.project_id=p.id ORDER BY p.title, t.title;

-- after: exactly one new row
SELECT count(*) FROM public.tasks;   -- expect 17
```

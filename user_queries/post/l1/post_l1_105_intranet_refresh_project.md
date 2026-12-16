---
id: post_l1_105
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

We archived the intranet sunset work, but now we want a refresh — create a new project called Intranet Refresh in gray.

## Expected API calls

1. `GET /task-projects`
2. `POST /task-projects`

## Ground truth

**Created in:** `task_projects`

| Column | Value | Source |
|---|---|---|
| `title` | Intranet Refresh | agent |
| `color` | `gray` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `task_projects` goes from 5 to 6.

**Side effects:** None. The archived project is not touched.

**Graded strictly:** exactly one new row, `title`, `color`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The query says create, and names the new project.

**Discriminators.** `Legacy Intranet Sunset` is `is_active = false` and also gray. Reactivating or renaming it revives the wrong scope — switching the intranet off, not refreshing it — and is the failure this item catches.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (1 → L1).** `task_projects` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, color, is_active::text FROM task_projects ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.task_projects;   -- expect 6
```

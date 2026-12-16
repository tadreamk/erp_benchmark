---
id: get_l2_021
category: GET
difficulty: L2
tables: [tasks, task_projects]
feature: task_projects
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many tasks are filed under each live project?

## Expected API calls

1. `GET /task-projects`
2. `GET /tasks`

## Ground truth

4 row(s). Ordered by task count desc, then `project`.

| project | tasks |
|---|---|
| Platform Modernisation | 6 |
| Customer Onboarding Revamp | 2 |
| Q3 Compliance Review | 2 |
| Office Relocation | 1 |

## Reasoning

**Resolution path.** A LEFT JOIN from projects keeps a live project with no tasks; the question asks how work is spread, which includes the empty ones.

**Discriminators.** Five tasks have a null `project_id` and belong to no project — they vanish from this view entirely, which is correct here but means the counts do not sum to 16. `Legacy Intranet Sunset` is archived and excluded even though it still holds no tasks either way.

**Visibility.** V6 — full visibility.

**Tables (2 → L2).** `task_projects` supplies the live project list including empties; `tasks` supplies the counts.

## Verification SQL

```sql
SELECT p.title AS project, count(t.id)::text AS tasks FROM task_projects p LEFT JOIN tasks t ON t.project_id=p.id WHERE p.is_active GROUP BY p.title ORDER BY count(t.id) DESC, p.title;
```

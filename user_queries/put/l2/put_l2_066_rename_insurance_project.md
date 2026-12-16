---
id: put_l2_066
category: PUT
difficulty: L2
tables: [task_projects, tasks]
feature: task_projects
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Rename the project that the overdue insurance renewal sits under to Kowloon East Office Move.

## Expected API calls

1. `GET /tasks`
2. `GET /task-projects`
3. `PUT /task-projects/{id}`

## Ground truth

**Target record:** one row in `task_projects`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `title` | `Office Relocation` | **`Kowloon East Office Move`** |
| `color` | `sky_blue` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None. The tasks keep their link to the project.

`task_projects` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** The insurance renewal is filed under `Office Relocation`.

**Discriminators.** The task has its own title, and renaming the task instead of the project is the main wrong-row failure. `Q3 Compliance Review` also holds an overdue-sounding item, the blocked vendor questionnaire, but the insurance task is not in it.

**Field derivation.** `title` → `Kowloon East Office Move`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (2 → L2).** `tasks` locates the insurance renewal; `task_projects` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.title, p.color, p.is_active::text FROM task_projects p JOIN tasks t ON t.project_id=p.id WHERE t.title ILIKE '%insurance%';
```

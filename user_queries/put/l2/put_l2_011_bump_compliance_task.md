---
id: put_l2_011
category: PUT
difficulty: L2
tables: [task_projects, tasks]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Whatever is still open on the compliance review needs to move up — make it urgent.

## Expected API calls

1. `GET /task-projects`
2. `GET /tasks`
3. `PUT /tasks/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `priority` | `urgent` | **`urgent`** |
| `title` | `Vendor security questionnaire` | unchanged |
| `status` | `blocked` | unchanged |

**Side effects:** A `task_high_priority` notification may fire; the task team is `ivan` alone.

`tasks` holds 16 rows; none changes.

## Reasoning

**Resolution path.** The project name resolves the project id; the open-status filter narrows to one task.

**Discriminators.** The task is **already** `urgent` — `Vendor security questionnaire`, which is also `blocked`. `Close the FY25 audit file` sits on the same project but is `completed`, so dropping the status filter gives two rows and an ambiguous write.

**Field derivation.** `priority` → `urgent`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`, the only grant that reaches project tasks. `felix`, who manages the completed audit-file task on this project, holds no such grant.

**Tables (2 → L2).** `task_projects` resolves the programme; `tasks` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.title, t.priority, t.status FROM tasks t JOIN task_projects p ON p.id=t.project_id WHERE p.title='Q3 Compliance Review' AND t.status NOT IN ('completed','cancelled');
```

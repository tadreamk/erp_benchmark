---
id: put_l2_018
category: PUT
difficulty: L2
tables: [tasks, task_team_members]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Mark the dashboard rebuild as completed — the engineers said it is done.

## Expected API calls

1. `GET /tasks`
2. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `in_progress` | **`completed`** |
| `title` | `Rebuild the customer dashboard` | unchanged |
| `task_member_username` | `steve` | unchanged |

**Side effects:** None — completing a task writes no notification in this dataset.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** "The dashboard rebuild" is `Rebuild the customer dashboard`, managed by `steve`, the engineer whose call it is; the task moves from `in_progress` to `completed`.

**Discriminators.** Only one task matches. `Write acceptance criteria for the search filter` is also engineering work in progress, and `Maintain the engineering onboarding guide` is another open-ended engineering task — neither is the dashboard. The task's team (`steve`, `quinn`, `ivan`, `sally`) is unchanged by the status write.

**Field derivation.** `status` → `completed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`, the grant that reaches tasks. Asked by `felix` (no `task-projects` grant) this is denied.

**Tables (2 → L2).** `tasks` is the write target; `task_team_members` identifies the manager who owns the work.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.title, t.status, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' WHERE t.title ILIKE '%customer dashboard%';
```

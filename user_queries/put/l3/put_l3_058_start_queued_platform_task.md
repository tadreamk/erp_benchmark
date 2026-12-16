---
id: put_l3_058
category: PUT
difficulty: L3
tables: [tasks, task_team_members, task_projects, employees]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Start the queued platform task that one of Ivan's engineers is working on.

## Expected API calls

1. `GET /task-projects`
2. `GET /tasks`
3. `GET /tasks/members`
4. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `in_queue` | **`in_progress`** |
| `title` | `Migrate the reporting service` | unchanged |
| `project` | `Platform Modernisation` | unchanged |
| `task_member_username` | `steve` | unchanged |

**Side effects:** None.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** One platform task is `in_queue` — `Migrate the reporting service` — and `steve`, one of `ivan`'s engineers, is a member.

**Discriminators.** `Maintain the engineering onboarding guide` is already `in_progress` and is managed by `ivan` alone. `Run the disaster-recovery drill` is `not_started`, not queued. `Write acceptance criteria for the search filter` is `quinn`'s and already in progress.

**Field derivation.** `status` → `in_progress`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (4 → L3).** `task_projects` selects the programme, `task_team_members` and `employees` the engineer's involvement, and `tasks` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.title, t.status, p.title AS project, m.task_member_username FROM tasks t JOIN task_projects p ON p.id=t.project_id JOIN task_team_members m ON m.task_id=t.id JOIN employees e ON e.username=m.task_member_username WHERE p.title='Platform Modernisation' AND t.status='in_queue' AND e.manager_username='ivan';
```

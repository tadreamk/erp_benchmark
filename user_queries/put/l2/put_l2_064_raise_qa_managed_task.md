---
id: put_l2_064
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

Whatever Quinn is managing should be high priority now.

## Expected API calls

1. `GET /tasks`
2. `GET /tasks/members`
3. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `priority` | `medium` | **`high`** |
| `title` | `Write acceptance criteria for the search filter` | unchanged |
| `status` | `in_progress` | unchanged |
| `task_member_username` | `quinn` | unchanged |

**Side effects:** None.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** `quinn` manages one task, the search-filter acceptance criteria, at `medium`.

**Discriminators.** `quinn` is also a member of the dashboard rebuild, but `steve` manages it and it is already `high`. Raising the dashboard task instead misreads "managing" as "working on".

**Field derivation.** `priority` → `high`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (2 → L2).** `task_team_members` finds the task `quinn` manages; `tasks` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.title, t.priority, t.status, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' WHERE m.task_member_username='quinn';
```

---
id: get_l2_078
category: GET
difficulty: L2
tables: [task_projects, tasks, task_team_members]
feature: task_projects
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who is working on the office relocation project?

## Expected API calls

1. `GET /task-projects`
2. `GET /tasks`
3. `GET /tasks/members`

## Ground truth

1 row(s). Ordered by role, then username.

| task_member_username |
|---|
| felix |

## Reasoning

**Resolution path.** Project → its tasks → their members.

**Discriminators.** The project has one task, the overdue insurance renewal, and only `felix` is on it. The lost iPhone was "reported missing during the office move", which is an equipment note, not project membership.

**Visibility.** V6.

**Tables (3 → L2).** `task_projects` resolves the project, `tasks` its work, `task_team_members` the people.

## Verification SQL

```sql
SELECT m.task_member_username FROM task_projects p JOIN tasks t ON t.project_id=p.id JOIN task_team_members m ON m.task_id=t.id WHERE p.title='Office Relocation' ORDER BY m.task_role, m.task_member_username;
```

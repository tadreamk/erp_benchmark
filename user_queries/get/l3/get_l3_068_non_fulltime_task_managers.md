---
id: get_l3_068
category: GET
difficulty: L3
tables: [task_team_members, tasks, employees, contracts]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Is anyone who is not on a full-time contract managing a task?

## Expected API calls

1. `GET /tasks`
2. `GET /tasks/members`
3. `GET /employees`
4. `GET /contracts`

## Ground truth

1 row(s). Ordered by `title`.

| title | task_member_username |
|---|---|
| Write acceptance criteria for the search filter | quinn |

## Reasoning

**Resolution path.** Manager rows → task → person → **active** contract's employment type.

**Discriminators.** `quinn` (Part-time) manages the acceptance-criteria task. Her old `Intern` contract is inactive — joining without `is_active` would list her twice. `mark` is the other non-full-time person and manages nothing.

**Visibility.** V6.

**Tables (4 → L3).** `task_team_members`, `tasks`, `employees` and `contracts`.

## Verification SQL

```sql
SELECT t.title, m.task_member_username FROM task_team_members m JOIN tasks t ON t.id=m.task_id JOIN employees e ON e.username=m.task_member_username JOIN contracts k ON k.username=e.username AND k.is_active WHERE m.task_role='manager' AND k.employment_type <> 'Full-time' ORDER BY t.title;
```

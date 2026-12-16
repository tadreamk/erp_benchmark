---
id: get_l2_074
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

For each open urgent or critical task, which project is it filed under?

## Expected API calls

1. `GET /tasks`
2. `GET /task-projects`

## Ground truth

3 row(s). Ordered by priority, then title.

| title | project |
|---|---|
| Renew the office insurance policy | Office Relocation |
| Vendor security questionnaire | Q3 Compliance Review |
| Restore payroll run before cut-off | — |

## Reasoning

**Resolution path.** Left join, because a task need not belong to a project.

**Discriminators.** `Restore payroll run before cut-off` is critical and has no project — an inner join silently drops the most urgent task in the company. `Close the FY25 audit file` is high and completed.

**Visibility.** V6.

**Tables (2 → L2).** `tasks` gives priority and status; `task_projects` names the project.

## Verification SQL

```sql
SELECT t.title, p.title AS project FROM tasks t LEFT JOIN task_projects p ON p.id=t.project_id WHERE t.priority IN ('urgent','critical') AND t.status NOT IN ('completed','cancelled') ORDER BY t.priority, t.title;
```

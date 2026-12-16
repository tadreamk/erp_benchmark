---
id: get_l3_006
category: GET
difficulty: L3
tables: [tasks, task_team_members, employees, task_projects]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who is carrying open work on the live projects, and how many open tasks does each person have?

## Expected API calls

1. `GET /tasks`
2. `GET /tasks/members`
3. `GET /employees`
4. `GET /task-projects`

## Ground truth

7 row(s). Ordered by open-task count desc, then name.

| preferred_name | open_tasks |
|---|---|
| HO Chi Wai Ivan | 6 |
| CHOW Ka Ho Sally | 3 |
| LEE Chun Kit Felix | 3 |
| TAM Hoi Ying Quinn | 2 |
| WONG Sze Man Hannah | 2 |
| YIP Tsz Hin Steve | 2 |
| CHAN Kar Lok Charles | 1 |

## Reasoning

**Resolution path.** Membership is the link between person and task; the project hop supplies the live filter that the task row alone cannot.

**Discriminators.** Five tasks have a null `project_id` — an inner join to `task_projects` silently drops them, so `Restore payroll run before cut-off` (on `charles`, `felix` and `hannah`) and `Publish the revised leave policy` vanish along with the work they represent. That is correct for *this* question, which asks about project work, but an agent should say so rather than present the count as total workload. `mark` sits on no task at all and is correctly absent. Managers count as carrying work here.

**Visibility.** V6 — full visibility; `charles` holds every grant.

**Tables (4 → L3).** `task_team_members` links people to tasks, `tasks` supplies the open filter, `employees` the names, `task_projects` the live-project filter.

## Verification SQL

```sql
SELECT e.preferred_name, count(DISTINCT t.id)::text AS open_tasks FROM task_team_members m JOIN tasks t ON t.id=m.task_id JOIN employees e ON e.username=m.task_member_username JOIN task_projects p ON p.id=t.project_id WHERE t.status NOT IN ('completed','cancelled') AND p.is_active GROUP BY e.preferred_name ORDER BY count(DISTINCT t.id) DESC, e.preferred_name;
```

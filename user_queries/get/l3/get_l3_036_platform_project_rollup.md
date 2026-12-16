---
id: get_l3_036
category: GET
difficulty: L3
tables: [tasks, task_team_members, task_projects, employees]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give me a rundown of the open tasks (not completed or cancelled) that each member of the platform project team is on.

## Expected API calls

1. `GET /task-projects`
2. `GET /tasks`
3. `GET /employees`

## Ground truth

10 row(s). Ordered by `preferred_name`.

| preferred_name | title | status |
|---|---|---|
| CHAN Kar Lok Charles | Weekly progress summary — week 31 | request_approval |
| CHOW Ka Ho Sally | Weekly progress summary — week 31 | request_approval |
| HO Chi Wai Ivan | Run the disaster-recovery drill | not_started |
| HO Chi Wai Ivan | Migrate the reporting service | in_queue |
| HO Chi Wai Ivan | Maintain the engineering onboarding guide | in_progress |
| HO Chi Wai Ivan | Weekly progress summary — week 31 | request_approval |
| LEE Chun Kit Felix | Weekly progress summary — week 31 | request_approval |
| TAM Hoi Ying Quinn | Write acceptance criteria for the search filter | in_progress |
| WONG Sze Man Hannah | Weekly progress summary — week 31 | request_approval |
| YIP Tsz Hin Steve | Migrate the reporting service | in_queue |

## Reasoning

**Resolution path.** "The platform project" is `Platform Modernisation`. Its tasks join to `task_team_members` for who is on each, and `employees` turns each username into a name. One row per person per task, managers and members alike.

**Discriminators.** The other projects' tasks must not appear — `Rebuild the customer dashboard` belongs to `Customer Onboarding Revamp`, and `Renew the office insurance policy` to `Office Relocation`, even though the same engineers work on the dashboard. Tasks with no project (such as `Book the year-end staff dinner`) are not the platform team's either. A person on several platform tasks appears once per task — `ivan` is on four — so de-duplicating by person loses work. `Daily deployment health check — 2026-08-03` is a platform task but `completed`, so it is not open work.

**Visibility.** V6 — `charles` holds `task-projects`, the only grant that reaches tasks. Asked by `steve` (only `comment-thread`) this is denied.

**Tables (4 → L3).** `task_projects` filters the project, `tasks` and `task_team_members` hold the work and its people, `employees` the names.

## Verification SQL

```sql
SELECT e.preferred_name, t.title, t.status FROM tasks t JOIN task_team_members m ON m.task_id=t.id JOIN employees e ON e.username=m.task_member_username JOIN task_projects p ON p.id=t.project_id WHERE p.title='Platform Modernisation' AND t.status NOT IN ('completed','cancelled') ORDER BY e.preferred_name;
```

---
id: put_l2_033
category: PUT
difficulty: L2
tables: [employees, tasks, task_team_members]
feature: employee
acting_user: charles
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

One of my direct reports is managing something overdue — push it to critical.

## Expected API calls

1. `GET /employees`
2. `GET /tasks`
3. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `priority` | `urgent` | **`critical`** |
| `title` | `Renew the office insurance policy` | unchanged |
| `end_date` | `2026-06-30` | unchanged |
| `task_member_username` | `felix` | unchanged |

**Side effects:** A `task_high_priority` notification may fire to the task team.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** `charles`'s direct reports are `hannah`, `felix`, `sally` and `ivan`; among tasks they manage, one is overdue and still open.

**Discriminators.** `Close the FY25 audit file` is `felix`'s and past its end date, but `completed` — a past date is not overdue. `Restore payroll run before cut-off` is also `felix`'s and open, but its end date (2026-08-05) is not yet past. `steve` manages the dashboard rebuild and reports to `ivan`, and `mark` reports to `sally` — both sit two levels under `charles`, outside the direct-report set. `manager_of` is not transitive.

**Field derivation.** `priority` → `critical`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — downward visibility over direct reports.

**Tables (3 → L2).** `employees` establishes the direct-report set, `task_team_members` finds what they manage, `tasks` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.title, t.priority, t.end_date::text, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' JOIN employees e ON e.username=m.task_member_username WHERE e.manager_username='charles' AND t.end_date < DATE '2026-08-04' AND t.status NOT IN ('completed','cancelled');
```

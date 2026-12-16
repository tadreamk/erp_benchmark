---
id: put_l2_053
category: PUT
difficulty: L2
tables: [employees, task_team_members, tasks]
feature: task_management
acting_user: charles
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The task one of my direct reports is managing that is waiting on my sign-off — approve it and close it as completed.

## Expected API calls

1. `GET /employees`
2. `GET /tasks`
3. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `request_approval` | **`completed`** |
| `title` | `Publish the revised leave policy` | unchanged |
| `task_member_username` | `hannah` | unchanged |

**Side effects:** None.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** `charles`'s direct reports are `hannah`, `felix`, `sally` and `ivan`; among tasks they manage, one sits at `request_approval` — `hannah`'s revised leave policy.

**Discriminators.** `Weekly progress summary — week 31` is also at `request_approval`, but `charles` manages it personally, so it is not a direct report's task. Dropping the manager join returns both rows and makes the write ambiguous. The leave-policy task's `end_date` must not move.

**Field derivation.** `status` → `completed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — downward visibility over a direct report's work; `charles` also holds `task-projects`.

**Tables (3 → L2).** `employees` establishes the direct-report set, `task_team_members` finds who manages each task, `tasks` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.title, t.status::text, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' JOIN employees e ON e.username=m.task_member_username WHERE e.manager_username='charles' AND t.status='request_approval';
```

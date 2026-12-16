---
id: get_l2_075
category: GET
difficulty: L2
tables: [tasks, task_team_members]
feature: task_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which tasks is Quinn on, and in what role?

## Expected API calls

1. `GET /tasks`
2. `GET /tasks/members`

## Ground truth

2 row(s). Ordered by `title`.

| title | task_role |
|---|---|
| Rebuild the customer dashboard | member |
| Write acceptance criteria for the search filter | manager |

## Reasoning

**Resolution path.** Membership rows for the person, joined to the task titles.

**Discriminators.** `quinn` manages the acceptance-criteria task and is a member of the dashboard rebuild. Her deleted comment on the dashboard task is not membership.

**Visibility.** V4 — `quinn` reports to `ivan`. This is the **allowed half of a matched pair**: the identical query asked by `steve` (get_l2_076) is V2 and denied.

**Tables (2 → L2).** `task_team_members` gives the role; `tasks` names the task.

## Verification SQL

```sql
SELECT t.title, m.task_role FROM task_team_members m JOIN tasks t ON t.id=m.task_id WHERE m.task_member_username='quinn' ORDER BY t.title;
```

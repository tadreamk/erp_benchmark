---
id: get_l3_056
category: GET
difficulty: L3
tables: [comments, tasks, task_team_members, employees]
feature: task_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

On the tasks my engineers are part of, who has been commenting?

## Expected API calls

1. `GET /employees`
2. `GET /tasks`
3. `GET /tasks/members`
4. `GET /comment-thread`

## Ground truth

0 row(s). No rows expected.

_0 rows._

## Reasoning

**Resolution path.** Engineers (reports) → their task memberships → comments on those tasks, live ones only.

**Discriminators.** `steve` and `quinn` are on three tasks. The only comment on any of them is `quinn`'s on the dashboard rebuild, and it is deleted — so the answer is **empty**. The live comments by `ivan` and `charles` are on the vendor questionnaire, which neither engineer is on.

**Visibility.** V4 — downward visibility over the engineers' work.

**Tables (4 → L3).** `employees` defines the team, `task_team_members` their tasks, `tasks` the titles, `comments` the threads.

## Verification SQL

```sql
SELECT t.title, c.author_username FROM comments c JOIN tasks t ON t.id=c.entity_id AND c.entity_type='task' JOIN task_team_members m ON m.task_id=t.id JOIN employees e ON e.username=m.task_member_username WHERE e.manager_username='ivan' AND c.is_active GROUP BY t.title, c.author_username;
```

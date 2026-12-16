---
id: get_l2_077
category: GET
difficulty: L2
tables: [tasks, task_team_members]
feature: task_management
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which tasks is Mark on?

## Expected API calls

1. `GET /tasks`
2. `GET /tasks/members`

## Ground truth

0 row(s). No rows expected.

_0 rows._

## Reasoning

**Resolution path.** Membership rows for `mark`, joined to titles.

**Discriminators.** `mark` is on **no** task, so the correct answer is empty. `sally`, his manager, is on three tasks, and the staff dinner she manages is the tempting wrong answer for an agent that reads "Mark's team" into the question.

**Visibility.** V5 — skip-level gap. `mark` reports to `sally`, who reports to `charles`; the grant, not the chain, gives access.

**Tables (2 → L2).** `task_team_members` gives membership; `tasks` names the task.

## Verification SQL

```sql
SELECT t.title, m.task_role FROM task_team_members m JOIN tasks t ON t.id=m.task_id WHERE m.task_member_username='mark';
```

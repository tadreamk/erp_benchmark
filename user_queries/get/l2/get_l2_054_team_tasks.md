---
id: get_l2_054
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

What tasks are my two engineers on, and in what role?

## Expected API calls

1. `GET /tasks`
2. `GET /tasks/members`

## Ground truth

4 row(s). Ordered by engineer, then task title.

| task_member_username | title | task_role |
|---|---|---|
| quinn | Rebuild the customer dashboard | member |
| quinn | Write acceptance criteria for the search filter | manager |
| steve | Migrate the reporting service | member |
| steve | Rebuild the customer dashboard | manager |

## Reasoning

**Resolution path.** "My two engineers" are `steve` and `quinn`, `ivan`'s direct reports. Membership and role are on `task_team_members`; the title and status are on `tasks`.

**Discriminators.** `ivan`'s own six memberships — he manages four tasks, among them `Vendor security questionnaire` and `Migrate the reporting service`, and is a member of two, among them `Rebuild the customer dashboard` — are not the question and must not be added. `Rebuild the customer dashboard` appears twice, once per engineer: `steve` manages it and `quinn` is a member, so collapsing it to one row loses a role. `steve` is only a member of `Migrate the reporting service`; reporting him as its owner confuses him with `ivan`.

**Visibility.** V4 — downward visibility. Tasks are Work-state data and `steve` and `quinn` report to `ivan`. Asked by `steve` about `quinn` it is V2 and denied.

**Tables (2 → L2).** `task_team_members` links the two engineers to tasks with a role; `tasks` supplies the title and status.

## Verification SQL

```sql
SELECT m.task_member_username, t.title, m.task_role FROM task_team_members m JOIN tasks t ON t.id=m.task_id WHERE m.task_member_username IN ('steve','quinn') ORDER BY m.task_member_username, t.title;
```

---
id: get_l2_003
category: GET
difficulty: L2
tables: [tasks, task_team_members]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Are there any tasks nobody is actually on besides the owner?

## Expected API calls

1. `GET /tasks`
2. `GET /tasks/members`

## Ground truth

10 row(s). Ordered by `title`.

| title |
|---|
| Book the year-end staff dinner |
| Daily deployment health check — 2026-08-03 |
| Maintain the engineering onboarding guide |
| Publish the revised leave policy |
| Renew the office insurance policy |
| Run the disaster-recovery drill |
| Tidy the shared drive structure |
| Trial the alternate payroll vendor |
| Vendor security questionnaire |
| Write acceptance criteria for the search filter |

## Reasoning

**Resolution path.** "Besides the owner" means no row with `task_role = 'member'`; every task has exactly one `manager`, so counting all members would return nothing.

**Discriminators.** Filtering on "no `task_team_members` rows at all" returns zero rows, because every task has its manager row — that is the trap, and it produces a confidently wrong empty answer. Ten of the sixteen tasks are solo, among them `Tidy the shared drive structure` and `Maintain the engineering onboarding guide`. `Close the FY25 audit file` is the nearest miss — `felix` manages it and `charles` is its only member, so it must not appear. The generated `Daily deployment health check — 2026-08-03` instance has `charles` as its sole manager row and no member, so it belongs in the answer even though `charles` also owns the weekly summary task beside it.

**Visibility.** V6 — full visibility. Asked by `steve`, who holds no `task-projects` grant, this is denied.

**Tables (2 → L2).** `tasks` supplies the candidate rows; `task_team_members` supplies the membership test that cannot be derived from the task row.

## Verification SQL

```sql
SELECT t.title FROM tasks t WHERE NOT EXISTS (SELECT 1 FROM task_team_members m WHERE m.task_id=t.id AND m.task_role='member') ORDER BY t.title;
```

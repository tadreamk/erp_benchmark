---
id: post_l3_055
category: POST
difficulty: L3
tables: [task_team_members, tasks, task_projects, contracts]
feature: task_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add my part-time report to the not-started task in the Platform Modernisation project.

## Expected API calls

1. `GET /contracts`
2. `GET /task-projects`
3. `GET /tasks/members`
4. `POST /tasks/{id}/members`

## Ground truth

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the Run the disaster-recovery drill task id | agent |
| `task_member_username` | `quinn` | agent |
| `task_role` | `member` | agent |
| `added_by` | `ivan` | server |

**Row count:** `task_team_members` goes from 29 to 30.

**Side effects:** None.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `quinn` is `ivan`'s part-time report (`steve` is full-time). Of the Platform Modernisation tasks only the disaster-recovery drill is `not_started`.

**Discriminators.** `Migrate the reporting service` is `in_queue` and `Maintain the engineering onboarding guide` is `in_progress` — neither is not started. `Draft the Q4 hiring plan` and `Book the year-end staff dinner` are also not started but sit in another project or none. Adding `steve` instead of `quinn` misreads part-time.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V4 — `quinn` is `ivan`'s direct report, and `ivan` manages the drill.

**Tables (4 → L3).** `contracts` resolves who is part-time, `task_projects` and `tasks` the task, `task_team_members` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.title, t.status::text, p.title AS project, string_agg(m.task_member_username, ',') AS team FROM tasks t JOIN task_projects p ON p.id=t.project_id JOIN task_team_members m ON m.task_id=t.id WHERE p.title='Platform Modernisation' GROUP BY t.title, t.status, p.title ORDER BY t.status, t.title;

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

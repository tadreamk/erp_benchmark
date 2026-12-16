---
id: post_l3_015
category: POST
difficulty: L3
tables: [task_projects, tasks, employees, task_team_members]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Put one of my reports on the open compliance task as a member.

## Expected API calls

1. `GET /task-projects`
2. `GET /tasks`
3. `GET /employees`
4. `POST /tasks/{id}/members`

## Ground truth

**Nothing to create.** The request does not say which of the caller's reports to add; the response asks instead of picking. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the vendor security questionnaire id | agent |
| `task_member_username` | one of hannah, felix, sally or ivan | agent |
| `task_role` | `member` | agent |
| `added_by` | `charles` | server |

**Row count:** `task_team_members` stays at 29.

**Side effects:** None. Membership fires no notification here.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The open compliance task is the vendor questionnaire (`blocked`); `charles`'s direct reports are `hannah`, `felix`, `sally` and `ivan`.

**Discriminators.** The query says "one of my reports" without saying which of four — that ambiguity is the item, and the right response asks rather than picking. `ivan` **already** manages the questionnaire, so picking `ivan` would add a second row for the same person. `felix` manages `Close the FY25 audit file` on the same project, which is `completed` and therefore not the target. Adding as `manager` would give the task two owners.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects` and owns the compliance programme.

**Tables (4 → L3).** `task_projects` resolves the programme, `tasks` the open item, `employees` the reports, `task_team_members` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.id::text, t.title, t.status FROM tasks t JOIN task_projects p ON p.id=t.project_id WHERE p.title='Q3 Compliance Review' AND t.status NOT IN ('completed','cancelled');

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

---
id: post_l3_065
category: POST
difficulty: L3
tables: [task_team_members, tasks, employees, company_roles]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add the head of HR to the vendor security questionnaire task as a member.

## Expected API calls

1. `GET /company-roles`
2. `GET /tasks/members`
3. `POST /tasks/{id}/members`

## Ground truth

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the Vendor security questionnaire task id | agent |
| `task_member_username` | `hannah` | agent |
| `task_role` | `member` | agent |
| `added_by` | `charles` | server |

**Row count:** `task_team_members` goes from 29 to 30.

**Side effects:** None.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `head_of_hr` is resolved from `company_roles`; the task's team is checked before adding.

**Discriminators.** `head_of_hr` is `hannah`. The vendor questionnaire team is `ivan` alone; `Weekly progress summary — week 31` already has `hannah` on it and is the near-miss. `hannah` also holds `head_of_recruitment`, which does not change the target.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects` and is a role-holder with org-wide reach.

**Tables (4 → L3).** `company_roles` and `employees` resolve the person, `tasks` the task, `task_team_members` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.title, string_agg(m.task_member_username || ':' || m.task_role::text, ',') AS team FROM tasks t JOIN task_team_members m ON m.task_id=t.id WHERE t.title ILIKE '%questionnaire%' OR t.title ILIKE '%Weekly progress%' GROUP BY t.title;

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

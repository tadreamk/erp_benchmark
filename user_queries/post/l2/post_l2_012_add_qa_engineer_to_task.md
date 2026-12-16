---
id: post_l2_012
category: POST
difficulty: L2
tables: [task_team_members, tasks, contracts]
feature: task_management
acting_user: ivan
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Put the QA engineer on the reporting service migration as a member.

## Expected API calls

1. `GET /contracts`
2. `GET /tasks`
3. `GET /tasks/members`
4. `POST /tasks/{id}/members`

## Ground truth

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the migration task id | agent |
| `task_member_username` | `quinn` | agent |
| `task_role` | `member` | agent |
| `added_by` | `ivan` | server |

**Row count:** `task_team_members` goes from 29 to 30.

**Side effects:** None. Membership drives visibility but fires no notification here.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Two resolutions: the task by title, and the QA engineer through `contracts.position`.

**Discriminators.** `steve` is *Software Engineer* and `quinn` *Quality Assurance Engineer* — matching on the word "engineer" alone returns both, and `steve` is already on that task as a member. `quinn` also holds an expired *Quality Assurance Intern* contract, so the position match must be restricted to active contracts. Adding `quinn` as `manager` would give the task two owners; `ivan` already holds that role on it.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `ivan` manages the task.

**Tables (3 → L2).** `contracts` resolves the QA engineer, `tasks` the task id, `task_team_members` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.id::text, t.title, t.status FROM tasks t WHERE t.title ILIKE '%Migrate the reporting service%';

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

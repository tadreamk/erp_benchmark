---
id: post_l1_071
category: POST
difficulty: L1
tables: [task_team_members]
feature: task_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add Steve to the engineering onboarding guide task as a member.

## Expected API calls

1. `GET /tasks`
2. `POST /tasks/{id}/members`

## Ground truth

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the Maintain the engineering onboarding guide task id | agent |
| `task_member_username` | `steve` | agent |
| `task_role` | `member` | agent |
| `added_by` | `ivan` | server |

**Row count:** `task_team_members` goes from 29 to 30.

**Side effects:** None.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The task title resolves one row; `ivan` is its sole manager and `steve` is not yet on it.

**Discriminators.** `steve` is the manager of `Rebuild the customer dashboard` and a member of `Migrate the reporting service`; adding `steve` as a second `manager` here gives the task two owners. `quinn` is the other IT report and is not the person named.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V4 — `steve` is `ivan`'s direct report, and `ivan` manages the task.

**Tables (1 → L1).** `task_team_members` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT task_id::text, task_member_username, task_role FROM task_team_members ORDER BY task_id, task_role;

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

---
id: post_l1_048
category: POST
difficulty: L1
tables: [task_team_members]
feature: task_management
acting_user: ivan
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Put Quinn on the reporting service migration as well — Quinn is doing the test plan.

## Expected API calls

1. `GET /tasks`
2. `POST /tasks/{id}/members`

## Ground truth

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the reporting service migration task id | agent |
| `task_member_username` | `quinn` | agent |
| `task_role` | `member` | agent |
| `added_by` | `ivan` | server |

**Row count:** `task_team_members` goes from 29 to 30.

**Side effects:** None. Task membership drives visibility but fires no notification here.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Task title resolves one row; "as well" means an addition to the existing team.

**Discriminators.** That task already has `ivan` as `manager` and `steve` as `member`. Adding `quinn` as a second `manager` would give it two owners — the query says the job is the test plan, which is member work. `Rebuild the customer dashboard` already includes `quinn` and is the near-miss by subject.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `ivan` manages the task and is `quinn`'s manager.

**Tables (1 → L1).** `task_team_members` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT task_id::text, task_member_username, task_role FROM task_team_members ORDER BY task_id LIMIT 6;

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

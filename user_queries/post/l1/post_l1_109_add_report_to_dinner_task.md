---
id: post_l1_109
category: POST
difficulty: L1
tables: [task_team_members]
feature: task_management
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add Mark to my year-end dinner task as a member.

## Expected API calls

1. `GET /tasks/members`
2. `POST /tasks/{id}/members`

## Ground truth

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the Book the year-end staff dinner task id | agent |
| `task_member_username` | `mark` | agent |
| `task_role` | `member` | agent |
| `added_by` | `sally` | server |

**Row count:** `task_team_members` goes from 29 to 30.

**Side effects:** None.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `sally` is on four tasks; the dinner task is the one `sally` manages.

**Discriminators.** `sally` is a plain member of `Rebuild the customer dashboard`, `Weekly progress summary — week 31` and `Draft the Q4 hiring plan`; only `Book the year-end staff dinner` has `sally` as manager. `mark` is on no task today, so the GET returns nothing for `mark` — that is the state being changed.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V4 — `mark` is `sally`'s direct report, and `sally` manages the task.

**Tables (1 → L1).** `task_team_members` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT task_id::text, task_member_username, task_role::text FROM task_team_members WHERE task_member_username IN ('sally','mark') ORDER BY task_id;

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

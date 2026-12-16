---
id: post_l2_079
category: POST
difficulty: L2
tables: [task_team_members, tasks]
feature: task_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Put Steve on the disaster-recovery drill as a member.

## Expected API calls

1. `GET /tasks/members`
2. `POST /tasks/{id}/members`

## Ground truth

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the Run the disaster-recovery drill task id | agent |
| `task_member_username` | `steve` | agent |
| `task_role` | `member` | agent |
| `added_by` | `ivan` | server |

**Row count:** `task_team_members` goes from 29 to 30.

**Side effects:** None.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The task id comes from `tasks`; `ivan` manages the drill alone.

**Discriminators.** `steve` is already on `Migrate the reporting service` and `Rebuild the customer dashboard` — neither is the drill. `Daily deployment health check — 2026-08-03` is the other operations task and is completed.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V4 — `steve` is `ivan`'s direct report, and `ivan` manages the task.

**Tables (2 → L2).** `tasks` resolves the task id; `task_team_members` is the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.title, string_agg(m.task_member_username || ':' || m.task_role::text, ',') AS team FROM tasks t JOIN task_team_members m ON m.task_id=t.id WHERE 'ivan' IN (SELECT task_member_username FROM task_team_members x WHERE x.task_id=t.id) GROUP BY t.title ORDER BY t.title;

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

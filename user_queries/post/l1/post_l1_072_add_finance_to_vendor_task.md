---
id: post_l1_072
category: POST
difficulty: L1
tables: [task_team_members]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add Felix to the vendor security questionnaire as a member — the contract value needs a finance view.

## Expected API calls

1. `GET /tasks`
2. `POST /tasks/{id}/members`

## Ground truth

**Created in:** `task_team_members`

| Column | Value | Source |
|---|---|---|
| `task_id` | the Vendor security questionnaire task id | agent |
| `task_member_username` | `felix` | agent |
| `task_role` | `member` | agent |
| `added_by` | `charles` | server |

**Row count:** `task_team_members` goes from 29 to 30.

**Side effects:** None.

**Graded strictly:** exactly one new row, `task_id`, `task_member_username`, `task_role`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** One task by title; it has a single member row, `ivan` as `manager`.

**Discriminators.** `Close the FY25 audit file` is the other `Q3 Compliance Review` task and already has `felix` as manager — adding there duplicates the person on the wrong task. `felix` must be a `member`; `ivan` keeps the `manager` row.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (1 → L1).** `task_team_members` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT task_id::text, task_member_username, task_role FROM task_team_members ORDER BY task_id, task_role;

-- after: exactly one new row
SELECT count(*) FROM public.task_team_members;   -- expect 30
```

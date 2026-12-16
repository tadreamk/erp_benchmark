---
id: post_l1_106
category: POST
difficulty: L1
tables: [tasks]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Create a critical task, due 31 December, to renew the analytics platform licence, starting today and not attached to any project.

## Expected API calls

1. `GET /tasks`
2. `POST /tasks`

## Ground truth

**Created in:** `tasks`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming the analytics licence renewal | agent |
| `priority` | `critical` | agent |
| `start_date` | `2026-08-04` | agent |
| `end_date` | `2026-12-31` | agent |
| `project_id` | `NULL` | agent |
| `status` | `not_started` | default |
| `slug` | derived from the title | server |
| `created_by` | `charles` | server |

**Row count:** `tasks` goes from 16 to 17.

**Side effects:** None. No team member is added.

**Graded strictly:** exactly one new row, `title`, `priority`, `start_date`, `end_date`, `project_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Before 1 January" makes the end date 31 December 2026, not 1 January. "Today" is `as_of`.

**Discriminators.** `Renew the office insurance policy` is the existing renewal task — urgent, overdue and about insurance. `Restore payroll run before cut-off` is the only other critical task. The licence itself is an asset on the register; this create is a task about it and does not touch that row.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects`, which gates task creation.

**Tables (1 → L1).** `tasks` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, priority::text, status::text, start_date::text, end_date::text FROM tasks ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.tasks;   -- expect 17
```

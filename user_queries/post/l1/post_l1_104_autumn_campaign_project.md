---
id: post_l1_104
category: POST
difficulty: L1
tables: [task_projects]
feature: task_projects
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Create a project for the autumn product campaign in pink.

## Expected API calls

1. `GET /task-projects`
2. `POST /task-projects`

## Ground truth

**Created in:** `task_projects`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming the autumn product campaign | agent |
| `color` | `pink` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `task_projects` goes from 5 to 6.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `color`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A new project; `pink` is a CHECK member.

**Discriminators.** `Customer Onboarding Revamp` is the only project that touches sales work, and it is green; filing the campaign there is the near-miss. `Pink` or `rose` would fail the CHECK.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (1 → L1).** `task_projects` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, color, is_active::text FROM task_projects ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.task_projects;   -- expect 6
```

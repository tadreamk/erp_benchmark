---
id: put_l1_075
category: PUT
difficulty: L1
tables: [tasks]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The payroll export problem is fixed and the run went through — close that task as done.

## Expected API calls

1. `GET /tasks`
2. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `in_progress` | **`completed`** |
| `title` | `Restore payroll run before cut-off` | unchanged |
| `priority` | `critical` | unchanged |
| `end_date` | `2026-08-05` | unchanged |

**Side effects:** None.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** The payroll export failure is the `critical` task `Restore payroll run before cut-off`, still `in_progress`.

**Discriminators.** `Trial the alternate payroll vendor` is the other payroll task; it is already `cancelled`, and completing it would rewrite history. `Close the FY25 audit file` is a finance task that is already `completed`. Priority and dates must not move.

**Field derivation.** `status` → `completed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects` and is a member of the task.

**Tables (1 → L1).** `tasks` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, status, priority, end_date::text FROM tasks WHERE title ILIKE '%payroll run%';
```

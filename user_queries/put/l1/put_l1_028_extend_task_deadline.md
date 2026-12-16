---
id: put_l1_028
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

Give Hannah another two weeks on the revised leave policy — I have not reviewed it yet.

## Expected API calls

1. `GET /tasks`
2. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `end_date` | `2026-08-12` | **`2026-08-26`** |
| `title` | `Publish the revised leave policy` | unchanged |
| `status` | `request_approval` | unchanged |
| `start_date` | `2026-07-15` | unchanged |

**Side effects:** None.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** Title match resolves the task; it sits at `request_approval` with an end date of 2026-08-12.

**Discriminators.** The status must **not** change — the query asks for time, not for the approval to be withdrawn. `chk_task_date_range` requires the new `end_date` to stay on or after `start_date` (2026-07-15), which any forward extension satisfies.

**Field derivation.** `end_date` → `2026-08-26`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects` and is the reviewer the task is waiting on. `hannah` manages the task but holds no `task-projects` grant.

**Tables (1 → L1).** `tasks` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, status, start_date::text, end_date::text FROM tasks WHERE title ILIKE '%leave policy%';
```

---
id: put_l1_074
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

The disaster-recovery drill has slipped by two weeks — move it to 26 September.

## Expected API calls

1. `GET /tasks`
2. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `start_date` | `2026-09-12` | **`2026-09-26`** |
| `end_date` | `2026-09-12` | **`2026-09-26`** |
| `title` | `Run the disaster-recovery drill` | unchanged |
| `status` | `not_started` | unchanged |

**Side effects:** None. The drill stays `not_started` with `ivan` as its manager.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** One task names the disaster-recovery drill. It is a single-day task, so "move it" shifts both `start_date` and `end_date` to the new day.

**Discriminators.** Moving only `end_date` leaves a two-week task that starts on 12 September, which is not what was asked. `Daily deployment health check — 2026-08-03` is the other single-day task and is already `completed`. `Migrate the reporting service` is the other platform task with a date in the autumn and must not move.

**Field derivation.** `start_date` → `2026-09-26`, `end_date` → `2026-09-26`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`, the only grant that reaches the task routes.

**Tables (1 → L1).** `tasks` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, start_date::text, end_date::text, status FROM tasks WHERE title ILIKE '%disaster-recovery%';
```

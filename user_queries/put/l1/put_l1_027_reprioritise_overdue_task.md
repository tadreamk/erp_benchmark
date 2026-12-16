---
id: put_l1_027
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

The office insurance lapsed at the end of June. Push that task to critical.

## Expected API calls

1. `GET /tasks`
2. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `priority` | `urgent` | **`critical`** |
| `title` | `Renew the office insurance policy` | unchanged |
| `status` | `in_progress` | unchanged |
| `end_date` | `2026-06-30` | unchanged |

**Side effects:** A `task_high_priority` notification may fire on escalation; the task team is `felix` alone.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** Title match resolves it; the task is `in_progress` with an `end_date` already past.

**Discriminators.** `Restore payroll run before cut-off` is **already** `critical` and also urgent-sounding — raising it again is a no-op. `Vendor security questionnaire` is the other `urgent` row but is blocked, not overdue.

**Field derivation.** `priority` → `critical`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`. `felix` created and manages the task but holds no `task-projects` grant, so the escalation comes from the CEO.

**Tables (1 → L1).** `tasks` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, priority, status, end_date::text FROM tasks WHERE title ILIKE '%insurance%';
```

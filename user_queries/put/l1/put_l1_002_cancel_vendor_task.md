---
id: put_l1_002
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

The security vendor never sent their SOC 2 report and we have dropped them. Cancel that piece of work.

## Expected API calls

1. `GET /tasks`
2. `PUT /tasks/{id}`

## Ground truth

**Target record:** one row in `tasks`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `blocked` | **`cancelled`** |
| `title` | `Vendor security questionnaire` | unchanged |
| `priority` | `urgent` | unchanged |

**Side effects:** None. Cancelling does not write a notification in this dataset.

`tasks` holds 16 rows; exactly one changes.

## Reasoning

**Resolution path.** The only `blocked` task is the vendor security questionnaire, so "that piece of work" resolves without ambiguity once the status filter is applied.

**Discriminators.** `Trial the alternate payroll vendor` is already `cancelled` and also mentions a vendor — cancelling it again is a no-op that looks like success. `Renew the office insurance policy` is the other stalled item, but it is `in_progress` and overdue, not blocked.

**Field derivation.** `status` → `cancelled`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects` (the only holder in this org) and sits above `ivan`, who created and manages the task. Asked by `felix` (no `task-projects` grant) this is denied and the status stays `blocked` — see `put_l1_048`.

**Tables (1 → L1).** `tasks` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, status, priority FROM tasks WHERE status='blocked';
```

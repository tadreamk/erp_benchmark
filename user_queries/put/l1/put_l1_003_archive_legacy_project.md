---
id: put_l1_003
category: PUT
difficulty: L1
tables: [task_projects]
feature: task_projects
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The intranet programme is finished with — take it out of the project picker.

## Expected API calls

1. `GET /task-projects`
2. `PUT /task-projects/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `task_projects`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `false` | **`false`** |
| `title` | `Legacy Intranet Sunset` | unchanged |
| `color` | `gray` | unchanged |

**Side effects:** None. Existing tasks keep their `project_id`; only new filing is blocked.

`task_projects` holds 5 rows; none changes.

## Reasoning

**Resolution path.** "Out of the picker" is `is_active = false` — projects are archived, never deleted, because tasks still reference them.

**Discriminators.** The row is **already** `is_active = false`, so the correct answer reports it as already archived rather than claiming a change. `Office Relocation` is the near-miss: also a finite programme that will end, but still live. Deleting rather than deactivating would orphan any task pointing at the project.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — full access; `charles` is the only `task-projects` holder. Asked by `sally` (no `task-projects` grant) this is denied.

**Tables (1 → L1).** `task_projects` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, color, is_active::text FROM task_projects WHERE title ILIKE '%Legacy Intranet%';
```

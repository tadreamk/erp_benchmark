---
id: put_l1_077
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

Change the office move project's colour to teal so it stands out from the platform work on the board.

## Expected API calls

1. `GET /task-projects`
2. `PUT /task-projects/{id}`

## Ground truth

**Target record:** one row in `task_projects`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `color` | `sky_blue` | **`teal`** |
| `title` | `Office Relocation` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None. The tasks filed under the project keep their link.

`task_projects` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** The office move is the `Office Relocation` project; `teal` is a member of the colour CHECK list.

**Discriminators.** `Platform Modernisation` is `indigo` and is the project it should stand out from — recolouring that one instead gets the request backwards. `Legacy Intranet Sunset` is archived and `gray`. A colour outside the CHECK list, such as "turquoise", would be rejected by the database.

**Field derivation.** `color` → `teal`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (1 → L1).** `task_projects` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, color, is_active::text FROM task_projects WHERE title ILIKE '%Relocation%';
```

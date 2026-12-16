---
id: put_l1_078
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

The customer onboarding project now covers the self-service portal as well — change its description to "Reducing time-to-first-value for new customers, including the self-service portal."

## Expected API calls

1. `GET /task-projects`
2. `PUT /task-projects/{id}`

## Ground truth

**Target record:** one row in `task_projects`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `description` | `Reducing time-to-first-value for new customers.` | **`Reducing time-to-first-value for new customers, including the self-service portal.`** |
| `title` | `Customer Onboarding Revamp` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None.

`task_projects` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** One project is about customer onboarding: `Customer Onboarding Revamp`. The new description keeps the existing sentence and adds the portal.

**Discriminators.** Staff onboarding is a different thing and lives in the onboarding workflows, not in a task project. `Platform Modernisation` also touches customer-facing work but is not the onboarding project. Replacing the description outright, dropping the time-to-first-value aim, loses information the request did not ask to remove.

**Field derivation.** `description` → `Reducing time-to-first-value for new customers, including the self-service portal.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `task-projects`.

**Tables (1 → L1).** `task_projects` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, description, is_active::text FROM task_projects WHERE title ILIKE '%Onboarding Revamp%';
```

---
id: get_l1_121
category: GET
difficulty: L1
tables: [tasks]
feature: task_management
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which tasks did Steve set up himself?

## Expected API calls

1. `GET /tasks`

## Ground truth

1 row(s). Ordered by `title`.

| title |
|---|
| Rebuild the customer dashboard |

## Reasoning

**Resolution path.** Who set a task up is `created_by`.

**Discriminators.** `steve` is also a member of `Migrate the reporting service`, but `ivan` created it. Being on a task is not creating it. One task qualifies: `Rebuild the customer dashboard`.

**Visibility.** V5 — skip-level gap. `steve` reports to `ivan`, who reports to `charles`; the chain alone stops at `ivan`. `charles`'s `task-projects` grant reaches the row.

**Tables (1 → L1).** `tasks` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM tasks WHERE created_by='steve' ORDER BY title;
```

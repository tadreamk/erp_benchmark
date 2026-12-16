---
id: get_l1_006
category: GET
difficulty: L1
tables: [task_projects]
feature: task_projects
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What projects can I file a task against right now?

## Expected API calls

1. `GET /task-projects`

## Ground truth

4 row(s). Ordered by `title`.

| title |
|---|
| Customer Onboarding Revamp |
| Office Relocation |
| Platform Modernisation |
| Q3 Compliance Review |

## Reasoning

**Resolution path.** "Right now" excludes archived projects — `is_active = false` means the project is closed to new work.

**Discriminators.** `Legacy Intranet Sunset` is `is_active = false` and is the only excluded row. It is the near-miss that matters: an agent that lists all 5 projects offers a retired one as a valid destination, which would then fail or mis-file on the write.

**Visibility.** V6 — full visibility.

**Tables (1 → L1).** `task_projects` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM task_projects WHERE is_active ORDER BY title;
```

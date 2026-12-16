---
id: get_l1_120
category: GET
difficulty: L1
tables: [tasks]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which open tasks are due in the next two weeks?

## Expected API calls

1. `GET /tasks`

## Ground truth

3 row(s). Ordered by `end_date`.

| title | end_date |
|---|---|
| Restore payroll run before cut-off | 2026-08-05 |
| Publish the revised leave policy | 2026-08-12 |
| Write acceptance criteria for the search filter | 2026-08-18 |

## Reasoning

**Resolution path.** An end date from `as_of` to fourteen days on, on a task that is still open.

**Discriminators.** `Vendor security questionnaire` is due on 20 August, two days outside. `Renew the office insurance policy` is already overdue (30 June), which is not "due in the next two weeks". The completed health check ended on 3 August, the day before `as_of`.

**Visibility.** V6 — full visibility.

**Tables (1 → L1).** `tasks` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title, end_date::text FROM tasks WHERE end_date BETWEEN DATE '2026-08-04' AND DATE '2026-08-18' AND status NOT IN ('completed','cancelled') ORDER BY end_date;
```

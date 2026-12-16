---
id: get_l1_005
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

Which tasks have blown their end date and still are not finished?

## Expected API calls

1. `GET /tasks`

## Ground truth

2 row(s). Ordered by `end_date`.

| title |
|---|
| Renew the office insurance policy |
| Weekly progress summary — week 31 |

## Reasoning

**Resolution path.** Two conditions, both required: `end_date` before `as_of`, and a status that is still open. Either alone gives the wrong set.

**Discriminators.** The trap is the `completed` and `cancelled` rows with past end dates — `Close the FY25 audit file` ended 2026-06-30, `Trial the alternate payroll vendor` ended 2026-07-31 and `Daily deployment health check — 2026-08-03` ended the day before `as_of`. All three are past their date and none is overdue. Dropping the status filter returns them and more than doubles the answer.

**Visibility.** V6 — full visibility. Asked by `steve` this is denied; `steve`'s only grant is `comment-thread`, not `task-projects`.

**Tables (1 → L1).** `tasks` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM tasks WHERE end_date < DATE '2026-08-04' AND status NOT IN ('completed','cancelled') ORDER BY end_date;
```

---
id: get_l1_009
category: GET
difficulty: L1
tables: [employees]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who has left the company but is still on the system?

## Expected API calls

1. `GET /employees`

## Ground truth

0 row(s). Ordered by `username`.

_0 rows._

## Reasoning

**Resolution path.** Departed staff are retained with `is_active = false` rather than deleted, so the answer is the inverse of the usual active filter. In this dataset no employee row is inactive, so the correct answer is that nobody has left.

**Discriminators.** All 8 employees are active, so all are excluded. Two near-misses tempt a non-empty answer. `hannah`'s old HR Executive contract and `quinn`'s intern contract are both inactive in `contracts` — but they are superseded contracts of people who are still employed, not departures, and they are not on this table. And `candy` is not on the system as an employee at all — a candidate with no `employees` row, so "still on the system" does not reach them.

**Visibility.** V6 — org-wide.

**Tables (1 → L1).** `employees` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username, preferred_name, manager_username FROM employees WHERE NOT is_active ORDER BY username;
```

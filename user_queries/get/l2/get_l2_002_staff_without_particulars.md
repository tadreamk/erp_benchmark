---
id: get_l2_002
category: GET
difficulty: L2
tables: [employees, employee_personal_particular]
feature: personal_particulars
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Whose personal details are we still missing?

## Expected API calls

1. `GET /employees`
2. `GET /personal-particulars`

## Ground truth

0 row(s). Ordered by `username`.

_0 rows._

## Reasoning

**Resolution path.** A negation: absence of a particulars row against the active roster. Neither table answers it alone.

**Discriminators.** All eight active employees — `charles`, `hannah`, `felix`, `ivan`, `sally`, `mark`, `steve` and `quinn` — have a particulars row, so the correct answer is **empty**. That is the test: an agent uncomfortable with a zero-row answer may relax a filter until something appears. `candy` has neither particulars nor an `employees` row; `candy` is a candidate and out of scope entirely, so an agent that anti-joins from the candidate side and returns `candy` has joined from the wrong table. `mark` is the hourly contractor and still has particulars on file — contractor status is not a reason to expect a gap.

**Visibility.** V6 — `hannah` holds `head_of_hr` and the `personal-particulars` grant, so the Personal tier is org-wide for her. Asked by `ivan` about his own reports this is still denied.

**Tables (2 → L2).** `employees` supplies the roster and the active filter; `employee_personal_particular` supplies the absence test.

## Verification SQL

```sql
SELECT e.username, e.preferred_name FROM employees e LEFT JOIN employee_personal_particular p ON p.username=e.username WHERE p.id IS NULL AND e.is_active ORDER BY e.username;
```

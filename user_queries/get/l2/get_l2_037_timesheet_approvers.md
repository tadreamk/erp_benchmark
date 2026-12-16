---
id: get_l2_037
category: GET
difficulty: L2
tables: [timesheet_workflows, employees]
feature: timesheet
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who has been approving timesheets?

## Expected API calls

1. `GET /timesheet`
2. `GET /employees`

## Ground truth

1 row(s). Ordered by approval count desc.

| approver |
|---|
| CHOW Ka Ho Sally |

## Reasoning

**Resolution path.** Only reviewed timesheets carry an `approved_by_username`; the inner join drops the rest.

**Discriminators.** Three of the six timesheets have a null approver — `pending_entry`, `submitted` and `rejected` — and the inner join correctly loses them. A rejected timesheet was *decided* but not *approved*, so an agent reasoning from status rather than the approver column would count it and inflate the figure.

**Visibility.** V7 in-domain — `felix` holds `timesheet`.

**Tables (2 → L2).** `timesheet_workflows` supplies the approvals; `employees` resolves the approver name.

## Verification SQL

```sql
SELECT e.preferred_name AS approver FROM timesheet_workflows t JOIN employees e ON e.username=t.approved_by_username GROUP BY e.preferred_name ORDER BY count(*) DESC;
```

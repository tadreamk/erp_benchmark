---
id: put_l3_040
category: PUT
difficulty: L3
tables: [timesheet_workflows, employees, contracts, company_roles]
feature: timesheet
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

My contractor has a timesheet that has been sitting submitted since July — send it back, they need to re-enter the hours.

## Expected API calls

1. `GET /timesheet`
2. `GET /employees`
3. `GET /contracts`
4. `PUT /timesheet/{id}/reject`

## Ground truth

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `submitted` | **`rejected`** |
| `period_month` | `2026-07` | unchanged |
| `total_hours` | `22.50` | unchanged |

**Side effects:** A `timesheet_rejected` notification fires to `mark`.

`timesheet_workflows` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** The reporting line plus the hourly contract resolves `mark`; one of `mark`'s six timesheets is `submitted`.

**Discriminators.** The `pending_entry` August row has zero hours and has never been submitted — "sitting" describes it just as well in plain language. The May timesheet is already `rejected` for over-claiming, and rejecting the July one for the same stated reason would look like a duplicate action on a different period.

**Field derivation.** `status` → `rejected`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `mark` is `sally`'s direct report; the contract hop is Compensation-tier and strictly beyond any grant `sally` holds, which is worth noting.

**Tables (4 → L3).** `timesheet_workflows` is the write target, `employees` the reporting line, `contracts` the hourly test, `company_roles` the seniority context.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.period_month, t.status::text, t.total_hours::text FROM timesheet_workflows t JOIN employees e ON e.username=t.employee_username JOIN contracts c ON c.username=e.username AND c.contract_pay_type='hourly' AND c.is_active LEFT JOIN company_roles cr ON cr.username=e.username AND cr.is_active WHERE e.manager_username='sally' AND t.status='submitted';
```

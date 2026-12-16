---
id: put_l2_076
category: PUT
difficulty: L2
tables: [timesheet_workflows, payslip_workflow]
feature: timesheet
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The contractor's timesheet that a payslip was issued from — set its status to confirmed.

## Expected API calls

1. `GET /payslip`
2. `GET /timesheet`
3. `PUT /timesheet/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `confirmed` | **`confirmed`** |
| `employee_username` | `mark` | unchanged |
| `period_month` | `2026-03` | unchanged |

**Side effects:** None.

`timesheet_workflows` holds 6 rows; none changes.

## Reasoning

**Resolution path.** One payslip links a timesheet: `mark`'s March payslip, built from the March timesheet.

**Discriminators.** The March timesheet is already `confirmed`, so the right response says so. April is `paid` but has no payslip behind it. A write would only bump `updated_at`.

**Field derivation.** `status` → `confirmed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `timesheet` and `payslip`.

**Tables (2 → L2).** `payslip_workflow` holds the link; `timesheet_workflows` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT t.employee_username, t.period_month, t.status FROM timesheet_workflows t JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id;
```

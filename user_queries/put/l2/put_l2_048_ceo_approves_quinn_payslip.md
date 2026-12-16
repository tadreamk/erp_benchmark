---
id: put_l2_048
category: PUT
difficulty: L2
tables: [payslip_workflow, employees]
feature: payslip
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Quinn's July payslip is stuck — approve it so Quinn gets paid.

## Expected API calls

1. `GET /payslip`
2. `PUT /payslip/{id}`

## Ground truth

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `ceo_approval` | **`employee_signature`** |
| `linked_expense_id` | `_(not selected)_` | **`<not graded: may be linked to the expense that pays the salary>`** |
| `employee_username` | `quinn` | unchanged |
| `payroll_month` | `2026-07` | unchanged |

**Side effects:** None beyond the status change. Creating an `expenses` row for paying the salary and linking it is also acceptable and is not graded.

`payslip_workflow` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** `quinn`'s July payslip sits at `ceo_approval`, the stage that belongs to the CEO; approving it moves it on to `employee_signature`, where `quinn` signs.

**Discriminators.** The other July payslips are not stuck at the CEO: `sally`'s is already at `employee_signature` and `steve`'s at `pending_payment`. Approving straight to `completed` skips `quinn`'s signature and is wrong. `hannah`'s and `ivan`'s June payslips are `completed` and must not move.

**Field derivation.** `status` → `employee_signature`, `linked_expense_id` → `<not graded: may be linked to the expense that pays the salary>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `payslip` and is the CEO approver for the `ceo_approval` stage. Asked by `ivan`, `quinn`'s manager without a `payslip` grant, this is denied.

**Tables (2 → L2).** `payslip_workflow` holds the row to approve; `employees` resolves the person named in the request.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username WHERE e.username='quinn' AND p.payroll_month='2026-07';
```

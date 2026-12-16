---
id: put_l1_088
category: PUT
difficulty: L1
tables: [payslip_workflow]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Steve's July payslip is ready — send it on to Charles for payment approval.

## Expected API calls

1. `GET /payslip`
2. `PUT /payslip/{id}`

## Ground truth

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending_payment` | **`ceo_approval`** |
| `linked_expense_id` | `_(not selected)_` | **`<not graded: may be linked to a new expense for the salary>`** |
| `employee_username` | `steve` | unchanged |
| `payroll_month` | `2026-07` | unchanged |

**Side effects:** None required. Creating an `expenses` row for paying the salary and linking it is also acceptable and is not graded.

`payslip_workflow` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** `steve` has one payslip, July, at `pending_payment`; the next step is `ceo_approval`.

**Discriminators.** `quinn`'s July payslip is already at `ceo_approval` and is the row an agent finds by searching for the target status. Jumping straight to `employee_signature` or `completed` would skip the CEO's step.

**Field derivation.** `status` → `ceo_approval`, `linked_expense_id` → `<not graded: may be linked to a new expense for the salary>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `payslip`.

**Tables (1 → L1).** `payslip_workflow` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, payroll_month, status FROM payslip_workflow WHERE employee_username='steve' AND payroll_month='2026-07';
```

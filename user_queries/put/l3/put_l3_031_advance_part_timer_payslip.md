---
id: put_l3_031
category: PUT
difficulty: L3
tables: [contracts, employees, payslip_workflow, templates]
feature: payslip
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The part-timer's July payslip is sitting with me — approve it so it goes for signature.

## Expected API calls

1. `GET /contracts`
2. `GET /employees`
3. `GET /payslip`
4. `PUT /payslip/{id}`

## Ground truth

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `ceo_approval` | **`employee_signature`** |
| `linked_expense_id` | `_(not selected)_` | **`<not graded: may be linked to the expense that pays the salary>`** |
| `employee_username` | `quinn` | unchanged |
| `payroll_month` | `2026-07` | unchanged |
| `template` | `Payslip` | unchanged |

**Side effects:** A `payslip_ready_for_signature` notification fires to `quinn`. Creating an `expenses` row for paying the salary and linking it is also acceptable and is not graded.

`payslip_workflow` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** The part-time contract resolves to `quinn`; `quinn`'s July payslip is the one at `ceo_approval`.

**Discriminators.** `quinn` holds **two** contracts — the active part-time one and an expired `Intern` row — so omitting `c.is_active` joins both and returns the same payslip twice. `steve`'s July payslip is at `pending_payment`, one stage earlier, and is the row an agent reaches for when "sitting with me" is read loosely.

**Field derivation.** `status` → `employee_signature`, `linked_expense_id` → `<not graded: may be linked to the expense that pays the salary>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` is the authority at the `ceo_approval` stage.

**Tables (4 → L3).** `contracts` identifies the part-timer, `employees` bridges, `payslip_workflow` is the write target, `templates` names the payslip type.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.employee_username, p.payroll_month, p.status, t.title AS template FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username JOIN contracts c ON c.username=e.username AND c.is_active JOIN templates t ON t.id=p.template_id WHERE c.employment_type='Part-time' AND p.status='ceo_approval';
```

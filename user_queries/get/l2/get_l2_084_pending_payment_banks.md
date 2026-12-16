---
id: get_l2_084
category: GET
difficulty: L2
tables: [payslip_workflow, employee_bank_account]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which payslips is finance still preparing (not yet sent to the CEO for payment approval), and which bank does each go to?

## Expected API calls

1. `GET /payslip`
2. `GET /bank-accounts`

## Ground truth

1 row(s). Single row.

| employee_username | payroll_month | bank_name |
|---|---|---|
| steve | 2026-07 | The Bank of East Asia |

## Reasoning

**Resolution path.** `pending_payment` is the status; the bank is on the employee's bank account row.

**Discriminators.** Only `steve`'s July payslip is `pending_payment`. `quinn`'s July payslip is at `ceo_approval` and `sally`'s at `employee_signature` — neither is ready to pay.

**Visibility.** V7 in-domain — `felix` holds `payslip` and `bank-accounts`.

**Tables (2 → L2).** `payslip_workflow` gives the status; `employee_bank_account` gives the bank.

## Verification SQL

```sql
SELECT p.employee_username, p.payroll_month, b.bank_name FROM payslip_workflow p JOIN employee_bank_account b ON b.username=p.employee_username WHERE p.status='pending_payment' AND p.is_active;
```

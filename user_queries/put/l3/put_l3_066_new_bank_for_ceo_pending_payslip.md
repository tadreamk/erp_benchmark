---
id: put_l3_066
category: PUT
difficulty: L3
tables: [employee_bank_account, employees, payslip_workflow, contracts]
feature: personal_particulars
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The person whose July payslip is waiting on the CEO has moved banks — it is now The Bank of East Asia, bank code 015, branch 601, account 015601000000077.

## Expected API calls

1. `GET /payslip`
2. `GET /bank-accounts`
3. `PUT /bank-accounts/{id}`

## Ground truth

**Target record:** one row in `employee_bank_account`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `bank_name` | `Hang Seng Bank` | **`The Bank of East Asia`** |
| `bank_code` | `024` | **`015`** |
| `branch_code` | `291` | **`601`** |
| `bank_account_number` | `024291000000010` | **`015601000000077`** |
| `username` | `quinn` | unchanged |

**Side effects:** None.

`employee_bank_account` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** One July payslip is at `ceo_approval` — `quinn`'s; `quinn` banks with Hang Seng.

**Discriminators.** `steve` already banks at The Bank of East Asia branch 601 and is the near-miss for an agent that searches by the new branch. The beneficiary name stays as it is.

**Field derivation.** `bank_name` → `The Bank of East Asia`, `bank_code` → `015`, `branch_code` → `601`, `bank_account_number` → `015601000000077`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `bank-accounts` and `payslip`.

**Tables (4 → L3).** `payslip_workflow` finds the payslip, `employees` and `contracts` the person, and `employee_bank_account` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT b.username, b.bank_name, b.bank_code, b.branch_code, b.bank_account_number FROM employee_bank_account b JOIN employees e ON e.username=b.username JOIN payslip_workflow p ON p.employee_username=e.username JOIN contracts k ON k.username=e.username AND k.is_active WHERE p.payroll_month='2026-07' AND p.status='ceo_approval';
```

---
id: put_l1_111
category: PUT
difficulty: L1
tables: [employee_bank_account]
feature: personal_particulars
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Sally's account has moved to branch 236 at the same bank — update the branch code.

## Expected API calls

1. `GET /bank-accounts`
2. `PUT /bank-accounts/{id}`

## Ground truth

**Target record:** one row in `employee_bank_account`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `branch_code` | `234` | **`236`** |
| `username` | `sally` | unchanged |
| `bank_name` | `The Bank of East Asia` | unchanged |
| `bank_code` | `015` | unchanged |
| `bank_account_number` | `015234000000005` | unchanged |

**Side effects:** None.

`employee_bank_account` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `sally` banks with The Bank of East Asia at branch 234.

**Discriminators.** `hannah` is at the same bank and the same branch 234 — an agent that matches on the branch instead of the person changes two rows. The bank code `015` and the account number stay as they are.

**Field derivation.** `branch_code` → `236`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `bank-accounts` for payroll.

**Tables (1 → L1).** `employee_bank_account` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, bank_name, bank_code, branch_code, bank_account_number FROM employee_bank_account WHERE username='sally';
```

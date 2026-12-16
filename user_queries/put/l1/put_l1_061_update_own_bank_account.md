---
id: put_l1_061
category: PUT
difficulty: L1
tables: [employee_bank_account]
feature: employee
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I have moved my salary account to Standard Chartered HK (bank code 003) — account 003478000000099 at branch 478. Please update my bank details.

## Expected API calls

1. `GET /bank-accounts (own row)`
2. `PUT /bank-accounts/{id}`

## Ground truth

**Target record:** one row in `employee_bank_account`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `bank_name` | `The Bank of East Asia` | **`Standard Chartered HK`** |
| `bank_code` | `015` | **`003`** |
| `branch_code` | `601` | **`478`** |
| `bank_account_number` | `015601000000009` | **`003478000000099`** |
| `username` | `steve` | unchanged |

**Side effects:** None.

`employee_bank_account` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** "My" is the caller; one bank-account row belongs to `steve`. The bank name and code follow the form already used for Standard Chartered rows.

**Discriminators.** `ivan` banks with Standard Chartered at branch 478 — the new details match `ivan`'s row — so an agent matching on the values rather than the caller would overwrite the manager's account. `mark` also banks with Standard Chartered, at branch 112.

**Field derivation.** `bank_name` → `Standard Chartered HK`, `bank_code` → `003`, `branch_code` → `478`, `bank_account_number` → `003478000000099`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access; the Personal tier is open to its subject even without a `bank-accounts` grant.

**Tables (1 → L1).** `employee_bank_account` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, bank_name, bank_code, branch_code, bank_account_number FROM employee_bank_account WHERE username='steve';
```

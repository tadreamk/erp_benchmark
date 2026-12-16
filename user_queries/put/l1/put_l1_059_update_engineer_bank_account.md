---
id: put_l1_059
category: PUT
difficulty: L1
tables: [employee_bank_account]
feature: employee
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Steve has moved his salary account to Hang Seng Bank — account 024291000000099 at branch 291. Update his bank details.

## Expected API calls

1. `GET /bank-accounts`
2. `PUT /bank-accounts/{id}`

## Ground truth

**Target record:** one row in `employee_bank_account`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `bank_name` | `The Bank of East Asia` | **`Hang Seng Bank`** |
| `bank_code` | `015` | **`024`** |
| `branch_code` | `601` | **`291`** |
| `bank_account_number` | `015601000000009` | **`024291000000099`** |
| `username` | `steve` | unchanged |

**Side effects:** None. The next payroll run pays into the new account.

`employee_bank_account` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** The employee resolves one bank-account row; the bank code `024` follows from the bank name, as on every other Hang Seng row.

**Discriminators.** `quinn` already banks with Hang Seng at branch 291 — the same bank and branch as the new details — so an agent matching on the new values edits `quinn`'s row. `bank_beneficiary_name` must stay `YIP TSZ HIN STEVE`; a bank move does not change the payee.

**Field derivation.** `bank_name` → `Hang Seng Bank`, `bank_code` → `024`, `branch_code` → `291`, `bank_account_number` → `024291000000099`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — Personal tier is self-or-HR/CEO, and `charles` holds `bank-accounts`. Its partner `put_l1_062` is the same instruction given by `quinn`, denied.

**Tables (1 → L1).** `employee_bank_account` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, bank_name, bank_code, branch_code, bank_account_number FROM employee_bank_account WHERE username='steve';
```

---
id: put_l1_110
category: PUT
difficulty: L1
tables: [employee_bank_account]
feature: personal_particulars
acting_user: mark
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Make sure the beneficiary name on my salary account reads KWOK HIU TUNG MARK.

## Expected API calls

1. `GET /bank-accounts (own row)`
2. `PUT /bank-accounts/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `employee_bank_account`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `bank_beneficiary_name` | `KWOK HIU TUNG MARK` | **`KWOK HIU TUNG MARK`** |
| `username` | `mark` | unchanged |
| `bank_name` | `Standard Chartered HK` | unchanged |

**Side effects:** None.

`employee_bank_account` holds 8 rows; none changes.

## Reasoning

**Resolution path.** `mark` has one bank account, at Standard Chartered.

**Discriminators.** The name already reads exactly as requested, upper case included. A write would only bump `updated_at` and pretend to have fixed something. `mark` holds no whitelist grants, but self-access on the own bank row does not need one.

**Field derivation.** `bank_beneficiary_name` → `KWOK HIU TUNG MARK`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access on the Personal tier.

**Tables (1 → L1).** `employee_bank_account` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, bank_name, bank_beneficiary_name FROM employee_bank_account WHERE username='mark';
```

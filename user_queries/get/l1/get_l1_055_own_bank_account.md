---
id: get_l1_055
category: GET
difficulty: L1
tables: [employee_bank_account]
feature: personal_particulars
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which bank is my salary paid into?

## Expected API calls

1. `GET /bank-accounts (scoped to the caller)`

## Ground truth

1 row(s). Single row.

| bank_name |
|---|
| The Bank of East Asia |

## Reasoning

**Resolution path.** "My" resolves to the caller, `steve`, from the JWT. One bank account row exists per employee.

**Discriminators.** `hannah` and `sally` also bank with `The Bank of East Asia` — same bank code `015`, but branch `234`, not `steve`'s `601`. An agent that drops the caller scope and matches on the bank returns three rows. Every other row belongs to someone else and must not appear.

**Visibility.** V1 — self-access. Bank details are Personal tier: self, HR or the CEO only. `steve` holds no `bank-accounts` grant, so his own row is all he can see.

**Tables (1 → L1).** `employee_bank_account` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT bank_name FROM employee_bank_account WHERE username='steve';
```

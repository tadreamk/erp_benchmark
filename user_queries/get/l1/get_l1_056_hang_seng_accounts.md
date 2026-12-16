---
id: get_l1_056
category: GET
difficulty: L1
tables: [employee_bank_account]
feature: personal_particulars
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which staff have their salary paid into Hang Seng Bank?

## Expected API calls

1. `GET /bank-accounts`

## Ground truth

3 row(s). Ordered by `username`.

| username |
|---|
| charles |
| felix |
| quinn |

## Reasoning

**Resolution path.** A filter on `bank_name`; `bank_code = '024'` identifies the same bank and gives the same rows.

**Discriminators.** The other 5 accounts are at `The Bank of East Asia` (`hannah`, `sally`, `steve`) and `Standard Chartered HK` (`ivan`, `mark`). The three Hang Seng rows sit at two branches — `charles` and `felix` at `388`, `quinn` at `291` — so an agent that groups by branch and reports one branch has under-answered.

**Visibility.** V7 in-domain — `felix` holds `bank-accounts` for payroll.

**Tables (1 → L1).** `employee_bank_account` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM employee_bank_account WHERE bank_name='Hang Seng Bank' ORDER BY username;
```

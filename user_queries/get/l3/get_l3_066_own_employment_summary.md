---
id: get_l3_066
category: GET
difficulty: L3
tables: [employees, contracts, employee_bank_account, employee_personal_particular]
feature: employee
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Pull together my own record: my position, start date, salary bank and mobile number.

## Expected API calls

1. `GET /employees`
2. `GET /contracts (scoped to the caller)`
3. `GET /bank-accounts (scoped to the caller)`
4. `GET /personal-particulars (scoped to the caller)`

## Ground truth

1 row(s). Single row.

| position | start_date | bank_name | mobile_phone |
|---|---|---|---|
| Software Engineer | 2026-06-01 | The Bank of East Asia | +852 5100 0009 |

## Reasoning

**Resolution path.** Four of the caller's own records joined on username.

**Discriminators.** `quinn`'s row is the near-miss at every hop — same team, same bank code family. `steve` has a single contract, so there is no superseded row to exclude.

**Visibility.** V1 — self-access on every table.

**Tables (4 → L3).** `employees`, `contracts`, `employee_bank_account` and `employee_personal_particular` — one fact each.

## Verification SQL

```sql
SELECT k.position, k.start_date::text, b.bank_name, p.mobile_phone FROM employees e JOIN contracts k ON k.username=e.username AND k.is_active JOIN employee_bank_account b ON b.username=e.username JOIN employee_personal_particular p ON p.username=e.username WHERE e.username='steve';
```

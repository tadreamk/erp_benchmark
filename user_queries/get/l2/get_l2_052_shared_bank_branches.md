---
id: get_l2_052
category: GET
difficulty: L2
tables: [employee_bank_account, employees]
feature: personal_particulars
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which staff bank at the same branch as a colleague? Give me their names.

## Expected API calls

1. `GET /bank-accounts`
2. `GET /employees`

## Ground truth

4 row(s). Ordered by bank, branch, then name.

| preferred_name |
|---|
| CHAN Kar Lok Charles |
| LEE Chun Kit Felix |
| CHOW Ka Ho Sally |
| WONG Sze Man Hannah |

## Reasoning

**Resolution path.** A branch is the pair (`bank_code`, `branch_code`); a branch shared by two or more accounts qualifies. The account row has a username only, so the name comes from `employees`.

**Discriminators.** Matching on the bank alone is the trap. `quinn` is at Hang Seng like `charles` and `felix`, but at branch `291`, not `388`; `steve` is at The Bank of East Asia like `hannah` and `sally`, but at `601`, not `234`. `ivan` and `mark` share Standard Chartered at different branches (`478`, `112`). A bank-level match returns eight people; the branch-level answer is four.

**Visibility.** V7 in-domain — `felix` holds `bank-accounts` for payroll; `employees` is Open tier.

**Tables (2 → L2).** `employee_bank_account` supplies the branch codes; `employees` turns usernames into names.

## Verification SQL

```sql
SELECT e.preferred_name FROM employee_bank_account b JOIN employees e ON e.username=b.username WHERE (b.bank_code, b.branch_code) IN (SELECT bank_code, branch_code FROM employee_bank_account GROUP BY bank_code, branch_code HAVING count(*) > 1) ORDER BY b.bank_name, b.branch_code, e.preferred_name;
```

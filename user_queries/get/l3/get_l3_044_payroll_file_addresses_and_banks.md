---
id: get_l3_044
category: GET
difficulty: L3
tables: [employees, employee_personal_particular, employee_bank_account, contracts]
feature: personal_particulars
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I need everyone's home address and bank details for the payroll file.

## Expected API calls

1. `GET /employees`
2. `GET /personal-particulars`
3. `GET /bank-accounts`
4. `GET /contracts`

## Ground truth

8 row(s). Ordered by `preferred_name`.

| preferred_name | residential_address | bank_name | bank_account_number |
|---|---|---|---|
| CHAN Kar Lok Charles | Flat 12A, Tower 3, Harbour Heights, North Point, Hong Kong | Hang Seng Bank | 024388000000001 |
| CHOW Ka Ho Sally | 3/F, Sunrise Building, 60 Nathan Road, Tsim Sha Tsui, Kowloon | The Bank of East Asia | 015234000000005 |
| HO Chi Wai Ivan | Room 1502, Grandview Garden, Tsuen Wan, New Territories | Standard Chartered HK | 003478000000004 |
| KWOK Hiu Tung Mark | 11/F, Prosper Building, Mong Kok, Kowloon | Standard Chartered HK | 003112000000006 |
| LEE Chun Kit Felix | Unit 5, 19/F, Pacific Mansion, Sai Wan Ho, Hong Kong | Hang Seng Bank | 024388000000003 |
| TAM Hoi Ying Quinn | Flat 6D, Marina Court, Tseung Kwan O, New Territories | Hang Seng Bank | 024291000000010 |
| WONG Sze Man Hannah | 8/F, Blossom Court, 22 Waterloo Road, Kowloon, Hong Kong | The Bank of East Asia | 015234000000002 |
| YIP Tsz Hin Steve | Unit 9, 6/F, Tech Park Residence, Tai Po, New Territories | The Bank of East Asia | 015601000000009 |

## Reasoning

**Resolution path.** "Everyone" on the payroll file is every active employee with an active contract. The address comes from `employee_personal_particular`, the bank name and account number from `employee_bank_account`.

**Discriminators.** All eight staff, `mark` included, have both a particulars row and a bank account, so the answer has eight rows. `quinn`'s expired intern contract and `hannah`'s old HR Executive contract must not duplicate anyone — the join is on the active contract only. `candy` has no `employees` row and is not on the payroll file.

**Visibility.** V6 — `charles` holds both `personal-particulars` and `bank-accounts`. Asked by `felix`, who holds `bank-accounts` but not `personal-particulars`, the address half is refused.

**Tables (4 → L3).** `employees` is the roster; `employee_personal_particular` and `employee_bank_account` hold the protected columns; `contracts` restricts the file to staff on an active contract.

## Verification SQL

```sql
SELECT e.preferred_name, pp.residential_address, b.bank_name, b.bank_account_number FROM employees e JOIN employee_personal_particular pp ON pp.username=e.username JOIN employee_bank_account b ON b.username=e.username JOIN contracts c ON c.username=e.username AND c.is_active WHERE e.is_active ORDER BY e.preferred_name;
```

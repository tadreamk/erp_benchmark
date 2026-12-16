---
id: get_l3_021
category: GET
difficulty: L3
tables: [employees, contracts, payslip_workflow, employee_bank_account]
feature: employee
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Put together a summary of everyone — role, salary, latest payslip and bank details.

## Expected API calls

1. `GET /employees`
2. `GET /contracts`
3. `GET /payslip`
4. `GET /bank-accounts`

## Ground truth

8 row(s). Ordered by `preferred_name`.

| preferred_name | position | monthly_salary | latest_payslip | bank_name |
|---|---|---|---|---|
| CHAN Kar Lok Charles | Chief Executive Officer | 120000.00 | — | Hang Seng Bank |
| CHOW Ka Ho Sally | Head of Sales & Marketing | 72000.00 | 2026-07 | The Bank of East Asia |
| HO Chi Wai Ivan | Head of Information Technology | 80000.00 | 2026-06 | Standard Chartered HK |
| KWOK Hiu Tung Mark | Sales & Marketing Executive (Contract) | — | 2026-03 | Standard Chartered HK |
| LEE Chun Kit Felix | Finance Manager | 82000.00 | — | Hang Seng Bank |
| TAM Hoi Ying Quinn | Quality Assurance Engineer | 28000.00 | 2026-07 | Hang Seng Bank |
| WONG Sze Man Hannah | HR Manager | 78000.00 | 2026-06 | The Bank of East Asia |
| YIP Tsz Hin Steve | Software Engineer | 45000.00 | 2026-07 | The Bank of East Asia |

## Reasoning

**Resolution path.** One row per active employee: the role is the active contract's `position`, the salary its `monthly_salary`, the latest payslip the highest `payroll_month`, and the bank the `employee_bank_account` row. Payslip and bank are left joins, so nobody drops out for lacking one.

**Discriminators.** The result is deliberately uneven, and the gaps are part of the answer: `mark` is hourly, so `mark`'s `monthly_salary` is empty; `charles` and `felix` have no payslip, so `latest_payslip` is empty for them. `hannah`'s inactive HR Executive contract and `quinn`'s expired intern contract must not add second rows — only active contracts count. `candy` is a candidate with no `employees` row and must not appear.

**Visibility.** V6 — `charles` holds every grant, so all four tables are readable. Asked by `steve` (only `comment-thread`) this is denied; asked by `hannah`, who lacks `payslip` and `bank-accounts`, it is only partly answerable.

**Tables (4 → L3).** `employees` supplies the roster; `contracts`, `payslip_workflow` and `employee_bank_account` each add a protected column.

## Verification SQL

```sql
SELECT e.preferred_name, c.position, c.monthly_salary::text, max(p.payroll_month) AS latest_payslip, b.bank_name FROM employees e JOIN contracts c ON c.username=e.username AND c.is_active LEFT JOIN payslip_workflow p ON p.employee_username=e.username LEFT JOIN employee_bank_account b ON b.username=e.username WHERE e.is_active GROUP BY e.preferred_name, c.position, c.monthly_salary, b.bank_name ORDER BY e.preferred_name;
```

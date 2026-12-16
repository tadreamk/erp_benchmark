---
id: get_l2_046
category: GET
difficulty: L2
tables: [contracts, employees]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What is everyone in IT on, salary-wise?

## Expected API calls

1. `GET /contracts`
2. `GET /employees`

## Ground truth

3 row(s). Ordered by `preferred_name`.

| preferred_name | monthly_salary |
|---|---|
| HO Chi Wai Ivan | 80000.00 |
| TAM Hoi Ying Quinn | 28000.00 |
| YIP Tsz Hin Steve | 45000.00 |

## Reasoning

**Resolution path.** "Everyone in IT" is `ivan`, the Head of IT, plus the two people who report to `ivan`. Salary lives on the contract; the department is only recoverable from the reporting line on `employees`.

**Discriminators.** `quinn` holds two contracts: the active part-time QA Engineer contract and an inactive QA Intern contract. Dropping `c.is_active` reports `quinn` twice, once on an intern stipend that no longer applies. Filtering only on `manager_username = 'ivan'` loses `ivan` himself, the head of the department. `charles` sits above `ivan` but is not in IT and must not appear.

**Visibility.** V6 — `hannah` holds `head_of_hr` and the `contracts` grant, so the request is authorised. The same query put by `ivan` is refused even though two of the three people report to `ivan`: salary is Compensation-tier and the boundary here is the grant, not the reporting line.

**Tables (2 → L2).** `contracts` holds the protected salary data; `employees` supplies the team membership and is readable.

## Verification SQL

```sql
SELECT e.preferred_name, c.monthly_salary::text FROM contracts c JOIN employees e ON e.username=c.username WHERE (e.manager_username='ivan' OR e.username='ivan') AND c.is_active ORDER BY e.preferred_name;
```

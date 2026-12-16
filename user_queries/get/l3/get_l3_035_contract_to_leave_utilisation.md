---
id: get_l3_035
category: GET
difficulty: L3
tables: [contracts, employees, leave_entitlements, leave_requests]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Compare each person's contractual leave allowance with the entitlement recorded and what they have actually requested.

## Expected API calls

1. `GET /contracts`
2. `GET /employees`
3. `GET /leave-management/entitlements`
4. `GET /leave-management/requests`

## Ground truth

8 row(s). Ordered by `preferred_name`.

| preferred_name | contract_days | entitlement_days | annual_requests |
|---|---|---|---|
| CHAN Kar Lok Charles | 25 | 25.00 | 0 |
| CHOW Ka Ho Sally | 18 | 18.00 | 0 |
| HO Chi Wai Ivan | 20 | 20.00 | 0 |
| KWOK Hiu Tung Mark | 0 | — | 0 |
| LEE Chun Kit Felix | 20 | 20.00 | 1 |
| TAM Hoi Ying Quinn | 12 | 12.00 | 1 |
| WONG Sze Man Hannah | 20 | 20.00 | 1 |
| YIP Tsz Hin Steve | 15 | 15.00 | 0 |

## Reasoning

**Resolution path.** The contract states an allowance, the entitlement table records the granted balance, and requests are the consumption — three separate sources that need not agree.

**Discriminators.** They deliberately **do not** always agree: `mark` is an hourly contractor with contract days of 0 and no entitlement row, while `quinn` has 12 contract days and a 12-day entitlement. An agent that treats `contracts.annual_leave_days` as authoritative and ignores the entitlement table would report allowances for people who have none granted. `hannah`'s inactive HR Executive contract and `quinn`'s expired intern contract are excluded by `is_active`; without it both appear twice.

**Visibility.** V6 — `hannah` holds `head_of_hr`; the contract hop is Compensation-tier.

**Tables (4 → L3).** `contracts` supplies the stated allowance, `employees` the name, `leave_entitlements` the granted balance, `leave_requests` the consumption.

## Verification SQL

```sql
SELECT e.preferred_name, c.annual_leave_days::text AS contract_days, ent.amount::text AS entitlement_days, count(r.id)::text AS annual_requests FROM contracts c JOIN employees e ON e.username=c.username LEFT JOIN leave_entitlements ent ON ent.employee_username=c.username AND ent.leave_type='annual' AND ent.from_date='2026-01-01' LEFT JOIN leave_requests r ON r.employee_username=c.username AND r.leave_type='annual' WHERE c.is_active GROUP BY e.preferred_name, c.annual_leave_days, ent.amount ORDER BY e.preferred_name;
```

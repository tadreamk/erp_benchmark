---
id: get_l3_005
category: GET
difficulty: L3
tables: [leave_requests, leave_entitlements, employees, contracts]
feature: leave_management
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For everyone with an approved annual leave request this year, how many days are they entitled to and what is their employment type?

## Expected API calls

1. `GET /leave-management/requests`
2. `GET /leave-management/entitlements`
3. `GET /employees`
4. `GET /contracts`

## Ground truth

2 row(s). Ordered by `preferred_name`.

| preferred_name | entitled_days | employment_type |
|---|---|---|
| LEE Chun Kit Felix | 20.00 | Full-time |
| TAM Hoi Ying Quinn | 12.00 | Part-time |

## Reasoning

**Resolution path.** The entitlement join is keyed on employee **and** leave type **and** the current window — an entitlement is per-person, per-type, per-period.

**Discriminators.** Closed 2025 annual windows exist for `hannah` and `felix`. Omitting the `from_date` predicate joins both of `felix`'s windows and doubles his row, which reads as two entitlements rather than one superseded. `hannah`'s own annual request is still `pending` and `quinn`'s `remote_work` request is approved but not annual, so both are correctly excluded. `quinn` is part-time with 12 days against everyone else's 15–25, which is what makes the employment-type hop worth taking.

**Visibility.** V6 — `hannah` holds `head_of_hr`; the contract hop is Compensation-tier and would be denied to a manager caller.

**Tables (4 → L3).** `leave_requests` supplies the approved requests, `leave_entitlements` the balance, `employees` the display name, `contracts` the employment type.

## Verification SQL

```sql
SELECT e.preferred_name, ent.amount::text AS entitled_days, c.employment_type FROM leave_requests r JOIN employees e ON e.username=r.employee_username JOIN leave_entitlements ent ON ent.employee_username=r.employee_username AND ent.leave_type=r.leave_type AND ent.from_date='2026-01-01' JOIN contracts c ON c.username=e.username AND c.is_active WHERE r.leave_type='annual' AND r.status='approved' GROUP BY e.preferred_name, ent.amount, c.employment_type ORDER BY e.preferred_name;
```

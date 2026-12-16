---
id: get_l3_052
category: GET
difficulty: L3
tables: [equipment_management, employees, employee_personal_particular, contracts]
feature: equipment_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each person who has a company laptop, give me their mobile number and employment type.

## Expected API calls

1. `GET /equipment-management`
2. `GET /employees`
3. `GET /personal-particulars`
4. `GET /contracts`

## Ground truth

2 row(s). Ordered by name.

| preferred_name | mobile_phone | employment_type |
|---|---|---|
| TAM Hoi Ying Quinn | +852 5100 0010 | Part-time |
| YIP Tsz Hin Steve | +852 5100 0009 | Full-time |

## Reasoning

**Resolution path.** Assigned laptops → holder → personal particulars for the phone → active contract for the employment type.

**Discriminators.** The spare MacBook Air M3 is `available` and has no holder. `quinn` has two contracts — the old `Intern` one is inactive — so the employment type is `Part-time`, not both. `mark` holds a monitor, not a laptop.

**Visibility.** V6.

**Tables (4 → L3).** `equipment_management` gives the laptops, `employees` the holder, `employee_personal_particular` the mobile, `contracts` the employment type.

## Verification SQL

```sql
SELECT e.preferred_name, p.mobile_phone, c.employment_type FROM equipment_management m JOIN employees e ON e.username=m.assigned_username JOIN employee_personal_particular p ON p.username=e.username JOIN contracts c ON c.username=e.username AND c.is_active WHERE m.category='laptop' AND m.status='assigned' ORDER BY e.preferred_name;
```

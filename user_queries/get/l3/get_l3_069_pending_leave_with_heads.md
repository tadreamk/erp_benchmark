---
id: get_l3_069
category: GET
difficulty: L3
tables: [leave_requests, employees, company_roles, leave_entitlements]
feature: whitelist
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which pending leave requests are waiting on a manager who holds a company role (the CEO or a department head), and does the requester have an entitlement for that type of leave?

## Expected API calls

1. `GET /leave-management/requests`
2. `GET /employees`
3. `GET /company-roles`
4. `GET /leave-management/entitlements`

## Ground truth

3 row(s). Ordered by `created_at`.

| employee_username | leave_type | entitlement |
|---|---|---|
| hannah | annual | 20.00 |
| sally | maternal | 98.00 |
| steve | sick | — |

## Reasoning

**Resolution path.** Pending request → its manager must hold an active role → entitlement of the same type in the current window, left-joined.

**Discriminators.** All three pending requests sit with role holders (`charles` twice, `ivan` once). `steve`'s sick day has **no** sick entitlement — sick leave has no balance row by design — and must show `none`, not be dropped. `hannah`'s 2025 annual entitlement is a closed window and must not be matched.

**Visibility.** V6.

**Tables (4 → L3).** `leave_requests`, `employees`, `company_roles` and `leave_entitlements`.

## Verification SQL

```sql
SELECT l.employee_username, l.leave_type, le.amount::text AS entitlement FROM leave_requests l JOIN employees e ON e.username=l.employee_username JOIN company_roles r ON r.username=l.manager_username AND r.is_active LEFT JOIN leave_entitlements le ON le.employee_username=l.employee_username AND le.leave_type=l.leave_type AND le.from_date='2026-01-01' WHERE l.status='pending' ORDER BY l.created_at;
```

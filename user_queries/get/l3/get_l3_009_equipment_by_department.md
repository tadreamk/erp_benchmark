---
id: get_l3_009
category: GET
difficulty: L3
tables: [equipment_management, employees, contracts, company_roles]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which department heads are holding equipment — what is each one's job title, and what equipment do they hold?

## Expected API calls

1. `GET /equipment-management`
2. `GET /employees`
3. `GET /contracts`
4. `GET /company-roles`

## Ground truth

2 row(s). Ordered by `role_title`.

| preferred_name | position | category | description |
|---|---|---|---|
| CHAN Kar Lok Charles | Chief Executive Officer | parking_spot | Basement parking bay B2-14 |
| HO Chi Wai Ivan | Head of Information Technology | software | Analytics platform — annual site licence |

## Reasoning

**Resolution path.** Assignment reaches the person; the role join filters to leadership; the contract supplies the job title.

**Discriminators.** Three of the five assigned items belong to non-role-holders — `steve`, `quinn` and `mark` — and the role join correctly excludes them, which cuts the answer to two rows. `sally` is a department head by title but has no `company_roles` row and holds no equipment, so she is absent on both counts. `quinn` holds two contracts, one an expired intern contract, and `hannah` holds two contracts and two seats, so omitting `c.is_active` would duplicate either of them the moment they held equipment.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`. The `contracts` hop is Compensation-tier, so a caller without HR rights would get a narrower answer.

**Tables (4 → L3).** `equipment_management` supplies the assignments, `employees` the person, `company_roles` the leadership filter, `contracts` the job title.

## Verification SQL

```sql
SELECT e.preferred_name, c.position, q.category, q.description FROM equipment_management q JOIN employees e ON e.username=q.assigned_username JOIN company_roles cr ON cr.username=e.username AND cr.is_active JOIN contracts c ON c.username=e.username AND c.is_active WHERE q.status='assigned' ORDER BY cr.role_title;
```

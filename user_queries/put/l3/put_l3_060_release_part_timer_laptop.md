---
id: put_l3_060
category: PUT
difficulty: L3
tables: [equipment_management, employees, contracts, company_roles]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Our part-time engineer is moving to a desktop — put that person's laptop back in the spare pool.

## Expected API calls

1. `GET /contracts`
2. `GET /equipment-management`
3. `PUT /equipment-management/{id}`

## Ground truth

**Target record:** one row in `equipment_management`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `assigned` | **`available`** |
| `assigned_username` | `quinn` | **`NULL`** |
| `assigned_date` | `_(not selected)_` | **`<not graded: cleared to NULL, or left>`** |
| `description` | `MacBook Air 13" M4, 16GB / 512GB — general office build` | unchanged |
| `employment_type` | `Part-time` | unchanged |

**Side effects:** None.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** The only active part-time contract is `quinn`'s, and `quinn` holds the MacBook Air general office build.

**Discriminators.** `steve`'s MacBook Pro is the other assigned laptop and `steve` is full-time. Moving the laptop to `available` without clearing the assignee leaves it listed as both spare and `quinn`'s.

**Field derivation.** `status` → `available`, `assigned_username` → `NULL`, `assigned_date` → `<not graded: cleared to NULL, or left>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (4 → L3).** `contracts` gives the employment type, `employees` and `company_roles` confirm the person holds no role, and `equipment_management` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT q.description, q.status, q.assigned_username, k.employment_type FROM equipment_management q JOIN employees e ON e.username=q.assigned_username JOIN contracts k ON k.username=e.username AND k.is_active LEFT JOIN company_roles r ON r.username=e.username AND r.is_active WHERE q.category='laptop' AND k.employment_type='Part-time' AND r.id IS NULL;
```

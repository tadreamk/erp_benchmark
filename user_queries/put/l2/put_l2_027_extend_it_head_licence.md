---
id: put_l2_027
category: PUT
difficulty: L2
tables: [equipment_management, employees, company_roles]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Push the renewal on the site licence held by our IT lead out by a year.

## Expected API calls

1. `GET /equipment-management`
2. `GET /company-roles`
3. `PUT /equipment-management/{id}`

## Ground truth

**Target record:** one row in `equipment_management`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `renewal_date` | `2027-01-01` | **`2028-01-01`** |
| `description` | `Analytics platform — annual site licence` | unchanged |
| `total_seats` | `50` | unchanged |
| `assigned_username` | `ivan` | unchanged |

**Side effects:** An `equipment_renewal_due` notification schedule shifts with the date.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** The role resolves to `ivan`; the only software licence assigned to `ivan` is the analytics platform.

**Discriminators.** `total_seats` and `purchase_price` must not move — the query asks only for the date. Physical assets carry `warranty_expiry` rather than `renewal_date`, so an agent matching on "expiry" writes to the wrong column on the wrong row type.

**Field derivation.** `renewal_date` → `2028-01-01`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management` and the licence is assigned to `ivan`.

**Tables (3 → L2).** `company_roles` resolves the IT lead, `employees` bridges to the assignment, `equipment_management` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT q.description, q.renewal_date::text, q.total_seats::text, q.assigned_username FROM equipment_management q JOIN employees e ON e.username=q.assigned_username JOIN company_roles cr ON cr.username=e.username AND cr.role_title='head_of_it' AND cr.is_active WHERE q.category='software';
```

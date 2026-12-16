---
id: post_l3_057
category: POST
difficulty: L3
tables: [equipment_management, employees, contracts, company_roles]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Register a replacement laptop, serial SYNC7X2LMN05, bought today for 12,400, and assign it to the part-time member of my team.

## Expected API calls

1. `GET /company-roles`
2. `GET /employees`
3. `GET /contracts`
4. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `laptop` | agent |
| `description` | free text naming the replacement laptop | agent |
| `serial_number` | `SYNC7X2LMN05` | agent |
| `purchase_date` | `2026-08-04` | agent |
| `purchase_price` | `12400.00` | agent |
| `status` | `assigned` | agent |
| `assigned_username` | `quinn` | agent |
| `assigned_date` | `2026-08-04` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `purchase_date`, `purchase_price`, `status`, `assigned_username`, `assigned_date`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "My team" is the IT head's reports; `contracts` picks out the part-time one.

**Discriminators.** `quinn` is part-time and `steve` full-time. `quinn` already holds `SYNC7X2LMN02`; the replacement is a new asset, and editing that row's serial instead is the failure. `SYNC7X2LMN03` is the spare-pool laptop and could be assigned instead — but the query says a new one was bought.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (4 → L3).** `company_roles` gives the IT head, `employees` the team, `contracts` the part-timer, `equipment_management` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.manager_username, c.employment_type, eq.serial_number, eq.status FROM employees e JOIN contracts c ON c.username=e.username AND c.is_active LEFT JOIN equipment_management eq ON eq.assigned_username=e.username WHERE e.manager_username=(SELECT username FROM company_roles WHERE role_title='head_of_it' AND is_active) ORDER BY e.username;

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

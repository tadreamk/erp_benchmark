---
id: post_l2_046
category: POST
difficulty: L2
tables: [equipment_management, company_roles, employees]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The finance head's laptop is being repaired — register the loaner MacBook Pro 14-inch, serial SYNC7X2LMN06, that arrived today, and assign it to whoever heads up finance.

## Expected API calls

1. `GET /company-roles`
2. `GET /employees`
3. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `laptop` | agent |
| `description` | free text naming the loaner MacBook Pro 14-inch | agent |
| `serial_number` | `SYNC7X2LMN06` | agent |
| `status` | `assigned` | agent |
| `assigned_username` | `felix` | agent |
| `assigned_date` | `2026-08-04` | agent |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** An `equipment_assigned` notification to `felix` may be raised; `notifications` and `notification_recipients` may change.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `status`, `assigned_username`, `assigned_date`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The finance head comes from `company_roles` (`head_of_finance`); the laptop is a new asset, so it is a create with its serial from the request.

**Discriminators.** `SYNC7X2LMN03` is the existing `available` spare — issuing it instead registers nothing new and leaves the loaner off the register. `SYNC7X2LMN01` and `SYNC7X2LMN02` are already assigned to `steve` and `quinn`. `charles` (`ceo`) and `hannah` (`head_of_hr`) are the other role holders, not finance.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (3 → L2).** `company_roles` and `employees` resolve the finance head; `equipment_management` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.username, e.preferred_name FROM company_roles r JOIN employees e ON e.username=r.username WHERE r.role_title='head_of_finance' AND r.is_active;

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

---
id: post_l1_110
category: POST
difficulty: L1
tables: [equipment_management]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Register the new 24-inch portable monitor, serial SYNM3T8MON03, bought today for 2,150, and assign it to Quinn.

## Expected API calls

1. `GET /equipment-management`
2. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `monitor` | agent |
| `description` | free text naming the 24-inch portable monitor | agent |
| `serial_number` | `SYNM3T8MON03` | agent |
| `purchase_date` | `2026-08-04` | agent |
| `purchase_price` | `2150.00` | agent |
| `status` | `assigned` | agent |
| `assigned_username` | `quinn` | agent |
| `assigned_date` | `2026-08-04` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `purchase_date`, `purchase_price`, `status`, `assigned_username`, `assigned_date`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Assigning on creation means `status = 'assigned'` with an assignee and date, not the `available` used for spare stock.

**Discriminators.** `SYNM3T8MON01` is the only monitor on the register and is assigned to `mark`; it is one digit away and is the row a loose serial match would update. `quinn` already holds the MacBook Air `SYNC7X2LMN02` — a second item for `quinn` is fine.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT category, serial_number, status, assigned_username FROM equipment_management WHERE category IN ('monitor','laptop') ORDER BY serial_number;

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

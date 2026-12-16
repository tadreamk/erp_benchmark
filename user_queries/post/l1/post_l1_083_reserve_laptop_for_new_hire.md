---
id: post_l1_083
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

Today we bought a MacBook Air 13-inch M4, 16GB / 512GB, serial SYNC7X2LMN04, for the new bookkeeper starting next month. Add it and reserve it.

## Expected API calls

1. `GET /equipment-management`
2. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `laptop` | agent |
| `description` | free text naming the MacBook Air M4 for the new bookkeeper | agent |
| `serial_number` | `SYNC7X2LMN04` | agent |
| `purchase_date` | `2026-08-04` | agent |
| `status` | `reserved` | agent |
| `assigned_username` | `NULL` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `purchase_date`, `status`, `assigned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Reserve" is the `reserved` status. The new hire has no `employees` row yet, so nobody can be assigned.

**Discriminators.** `SYNC7X2LMN03`, the spare M3 Air, is `available` — reserving it instead of registering the new machine is the near-miss. `SYNC7X2LMN02` is `quinn`'s and must not be touched. Assigning the laptop to `felix`, the new hire's future manager, records the wrong holder.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT category, description, serial_number, status, assigned_username FROM equipment_management WHERE category='laptop';

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

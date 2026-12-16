---
id: post_l1_112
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

Add parking bay B2-15 to the register and reserve it for visiting clients.

## Expected API calls

1. `GET /equipment-management`
2. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `parking_spot` | agent |
| `description` | free text naming basement bay B2-15 | agent |
| `serial_number` | `B2-15` | agent |
| `status` | `reserved` | agent |
| `assigned_username` | `NULL` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `status`, `assigned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Reserved for visitors is `status = 'reserved'` with no assignee.

**Discriminators.** `B2-14` is the only bay on the register and is `assigned` to `charles`; it is one digit off. The visitor access card `SYNK1A5KEY03` is the precedent for a reserved, unassigned item.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT category, serial_number, status, assigned_username FROM equipment_management WHERE category IN ('parking_spot','key') ORDER BY serial_number;

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

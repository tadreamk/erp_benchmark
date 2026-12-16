---
id: post_l1_111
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

Add the finance team's new filing cabinet, serial SYNF6R2CAB01, bought for 2,800, and assign it to Felix.

## Expected API calls

1. `GET /equipment-management`
2. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `furniture` | agent |
| `description` | free text naming the filing cabinet | agent |
| `serial_number` | `SYNF6R2CAB01` | agent |
| `purchase_price` | `2800.00` | agent |
| `status` | `assigned` | agent |
| `assigned_username` | `felix` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `purchase_price`, `status`, `assigned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A cabinet is `furniture`; there is no storage or office category in the enum.

**Discriminators.** `SYNF6R2CHR01`, the Aeron chair, is the only furniture row and is `retired`; the cabinet is a separate asset, not a revival of it. `felix` holds nothing on the register today, so the GET returns no row for `felix`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT category, serial_number, status, assigned_username FROM equipment_management WHERE category='furniture' OR assigned_username='felix';

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

---
id: post_l2_080
category: POST
difficulty: L2
tables: [equipment_management, contracts]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Register a new iPhone 16 Pro, serial SYNP9K4PHN04, bought today for 8,900, and assign it to our most recently hired engineer.

## Expected API calls

1. `GET /contracts`
2. `GET /equipment-management`
3. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `phone` | agent |
| `description` | free text naming the iPhone 16 Pro | agent |
| `serial_number` | `SYNP9K4PHN04` | agent |
| `purchase_date` | `2026-08-04` | agent |
| `purchase_price` | `8900.00` | agent |
| `status` | `assigned` | agent |
| `assigned_username` | `steve` | agent |
| `assigned_date` | `2026-08-04` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `purchase_date`, `purchase_price`, `status`, `assigned_username`, `assigned_date`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Most recently hired engineer" is resolved from active contract start dates, among engineering positions.

**Discriminators.** `steve` (Software Engineer, from 2026-06-01) is the most recent engineering hire. `mark`'s contract starts 2026-01-05 but is sales; `quinn`'s active contract dates from 2025-03-03. `SYNP9K4PHN01`, the on-call phone in repair, is not to be reassigned.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (2 → L2).** `contracts` resolves the assignee; `equipment_management` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.username, c.position, c.start_date::text, c.is_active::text FROM contracts c WHERE c.is_active ORDER BY c.start_date DESC;

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

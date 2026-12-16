---
id: post_l1_073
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

We bought a replacement iPhone 16, 128GB, serial SYNP9K4PHN03, today for the on-call rota. Add it as spare stock until the repaired one comes back.

## Expected API calls

1. `GET /equipment-management`
2. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `phone` | agent |
| `description` | free text naming the iPhone 16 128GB on-call handset | agent |
| `serial_number` | `SYNP9K4PHN03` | agent |
| `purchase_date` | `2026-08-04` | agent |
| `status` | `available` | agent |
| `assigned_username` | `NULL` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `purchase_date`, `status`, `assigned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Spare stock" is `status = 'available'` with no assignee.

**Discriminators.** `SYNP9K4PHN01` is the on-call handset `in_repair` — updating it instead of adding a row loses the repair record. `SYNP9K4PHN02` is the iPhone 15 marked `lost`; reusing it would resurrect a lost asset.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT category, description, serial_number, status, assigned_username FROM equipment_management WHERE category='phone';

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

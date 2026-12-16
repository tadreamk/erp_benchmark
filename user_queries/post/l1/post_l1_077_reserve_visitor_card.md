---
id: post_l1_077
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

Add a visitor access card, serial SYNK1A5KEY04, and reserve it for the auditor coming in September.

## Expected API calls

1. `GET /equipment-management`
2. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `key` | agent |
| `description` | free text naming the visitor access card for the auditor | agent |
| `serial_number` | `SYNK1A5KEY04` | agent |
| `status` | `reserved` | agent |
| `assigned_username` | `NULL` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `serial_number`, `status`, `assigned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Reserve" is the `reserved` status; the auditor is not an employee, so no `assigned_username`.

**Discriminators.** `SYNK1A5KEY03` is the existing visitor card and is already `reserved` — updating it instead of adding the new card leaves one card for two visitors. Assigning the card to `felix`, who runs the audit, puts a visitor's card on staff.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT category, description, serial_number, status FROM equipment_management WHERE category='key';

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

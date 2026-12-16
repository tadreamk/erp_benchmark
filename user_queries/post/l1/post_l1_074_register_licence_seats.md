---
id: post_l1_074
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

Register our new 10-seat password-manager licence, key PM-2026-HK-0042, renewing on 1 March 2027. I hold it.

## Expected API calls

1. `GET /equipment-management`
2. `POST /equipment-management`

## Ground truth

**Created in:** `equipment_management`

| Column | Value | Source |
|---|---|---|
| `category` | `software` | agent |
| `description` | free text naming the password-manager licence | agent |
| `license_key` | `PM-2026-HK-0042` | agent |
| `total_seats` | `10` | agent |
| `renewal_date` | `2027-03-01` | agent |
| `status` | `assigned` | agent |
| `assigned_username` | `ivan` | agent |
| `created_by` | `ivan` | server |

**Row count:** `equipment_management` goes from 10 to 11.

**Side effects:** None.

**Graded strictly:** exactly one new row, `category`, `description`, `license_key`, `total_seats`, `renewal_date`, `status`, `assigned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Software rows carry `license_key`, `total_seats` and `renewal_date` instead of a serial number; "I hold it" assigns it to the caller.

**Discriminators.** The analytics platform site licence is the only existing software row, also assigned to `ivan`, renewing 1 January 2027 — editing it instead of adding the new licence is the failure. A software row has no serial number, so inventing one is wrong.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT category, description, license_key, total_seats::text, renewal_date::text, assigned_username FROM equipment_management WHERE category='software';

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 11
```

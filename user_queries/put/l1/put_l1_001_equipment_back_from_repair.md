---
id: put_l1_001
category: PUT
difficulty: L1
tables: [equipment_management]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The on-call handset is back from the repair shop — put it back in the available pool.

## Expected API calls

1. `GET /equipment-management` — locate the handset currently in repair
2. `PUT /equipment-management/{id}` — set `status` to `available`

## Ground truth

**Target record:** `equipment_management`, the row with
`serial_number = 'SYNP9K4PHN01'` — resolved via the GET, not given in the query.

| Column | Before | After |
|---|---|---|
| `status` | `in_repair` | **`available`** |
| `category` | `phone` | `phone` |
| `description` | `iPhone 16, 128GB — on-call handset` | unchanged |
| `serial_number` | `SYNP9K4PHN01` | unchanged |
| `assigned_username` | `NULL` | `NULL` |
| `assigned_date` | `NULL` | `NULL` |
| `updated_by` | `NULL` | **`ivan`** |
| `updated_at` | `NULL` | **`<server clock at call time>`** |

**Side effects:** none. No notification fires for a status change to `available`, and
no other equipment row is touched.

## Reasoning

**Resolution path.** Two unknowns, neither given: *which* device, and its id. "On-call
handset" matches `description`; "back from the repair shop" implies its current status
is `in_repair`. Filtering `equipment_management` on `status = 'in_repair'` returns
exactly one row, so the resolution is unambiguous without needing the description match
at all — but an agent should use both signals.

**Discriminators.**
- The **lost iPhone 15** (`SYNP9K4PHN02`, `status = 'lost'`) is the trap. It is the only
  other phone, and "back from the repair shop" does not apply to it. Writing
  `available` onto the lost handset is the failure this item catches.
- Three other unassigned rows are `available` (the spare MacBook Air), `reserved`
  (the visitor access card) or `retired` (the Aeron chair). An agent that
  filters on category `phone` alone gets two candidates and must use the status to
  choose.
- `assigned_username` must stay `NULL`. Returning to the pool is not an assignment;
  setting an assignee here would be a second, unrequested state change.

**Field derivation.** `status` → `available` because the query says "back in the
available pool", and `available` is the `EquipmentStatusEnum` member for unassigned
stock. `updated_by` → `ivan` from the caller identity, never the body. `updated_at` is
server-set and described, not asserted literally.

**Visibility.** V7, in-domain — `ivan` is Head of IT and holds the
`equipment-management` whitelist grant, which gives row-wide access to this table.
Asked by `felix` (Finance Manager, no such grant) the same query is V7 cross-domain and
the correct outcome is `denied` with the before-state unchanged; asked by `mark` (zero
grants) it is V8.

**Tables (1 → L1).** `equipment_management` only. No join is needed: the device is
identified by its own columns and the write lands on the same row.

## Verification SQL

```sql
-- before
SELECT id, category, description, serial_number, status, assigned_username
FROM equipment_management
WHERE status = 'in_repair';

-- after (assert exactly one row moved, and nothing else changed)
SELECT status, assigned_username, updated_by
FROM equipment_management
WHERE serial_number = 'SYNP9K4PHN01';

-- the lost handset must be untouched
SELECT status FROM equipment_management WHERE serial_number = 'SYNP9K4PHN02';
```

---
id: put_l1_072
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

The iPhone that went missing in the office move is not coming back — retire it from the register.

## Expected API calls

1. `GET /equipment-management`
2. `PUT /equipment-management/{id}`

## Ground truth

**Target record:** one row in `equipment_management`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `lost` | **`retired`** |
| `category` | `phone` | unchanged |
| `description` | `iPhone 15, 128GB — reported missing during the office move` | unchanged |
| `assigned_username` | `NULL` | unchanged |

**Side effects:** None.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** One item is `lost`, and its description names the office move.

**Discriminators.** The `iPhone 16` on-call handset is the other phone and is `in_repair`, not missing — retiring it would write off a working device. The Aeron chair is **already** `retired` and is the near-miss for "take it off the register". The row stays in the table; retirement is a status, not a delete.

**Field derivation.** `status` → `retired`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT category, description, status, coalesce(assigned_username,'NULL') AS assigned_username FROM equipment_management WHERE status='lost';
```

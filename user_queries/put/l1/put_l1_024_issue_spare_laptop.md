---
id: put_l1_024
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

Book one of the spare laptops for Mark.

## Expected API calls

1. `GET /equipment-management`
2. `PUT /equipment-management/{id}`

## Ground truth

**Target record:** one row in `equipment_management`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `available` | **`assigned`** |
| `assigned_username` | `` | **`mark`** |
| `assigned_date` | `_(not selected)_` | **`<call date>`** |
| `category` | `laptop` | unchanged |
| `description` | `MacBook Air 13" M3, 16GB / 256GB — spare pool` | unchanged |

**Side effects:** None — no notification is written for an equipment assignment in this dataset.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** "Spare" is `status = 'available'`; the only available row is the MacBook Air M3 from the spare pool, so it is assigned to `mark`, with `assigned_date` set to the day of the call.

**Discriminators.** The other two laptops are already `assigned` — the MacBook Pro M4 to `steve` and the MacBook Air M4 to `quinn` — and must not be taken from them. The visitor access card is `reserved`, not spare, and is not a laptop. `mark`'s assigned Dell monitor is a different asset and stays as it is.

**Field derivation.** `status` → `assigned`, `assigned_username` → `mark`, `assigned_date` → `<call date>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `ivan` is Head of IT and holds `equipment-management`. Asked by `mark` directly (no grants) the same booking is denied.

**Tables (1 → L1).** `equipment_management` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT category, description, status, assigned_username FROM equipment_management WHERE status='available';
```

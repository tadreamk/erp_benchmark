---
id: put_l1_034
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

Give the spare MacBook Air to Mark — the client visits start this week.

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

**Side effects:** An `equipment_assigned` notification fires to `mark`.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** One item is `available`, so "the spare" resolves on status alone; the description confirms it is the M3 Air.

**Discriminators.** Two other laptops exist and both are `assigned` — to `steve` and `quinn`. `mark` already holds a monitor, which is not a laptop and stays assigned. Reassigning one of those would take a machine off someone in post. The `in_repair` iPhone and `reserved` access card are also unassigned but not available.

**Field derivation.** `status` → `assigned`, `assigned_username` → `mark`, `assigned_date` → `<call date>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`. `mark` could not make this change: `mark` holds zero grants.

**Tables (1 → L1).** `equipment_management` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT category, description, status, assigned_username FROM equipment_management WHERE status='available';
```

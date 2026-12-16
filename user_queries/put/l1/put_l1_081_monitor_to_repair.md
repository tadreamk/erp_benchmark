---
id: put_l1_081
category: PUT
difficulty: L1
tables: [equipment_management]
feature: equipment_management
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Mark's monitor has a dead line across the panel — send it in for repair.

## Expected API calls

1. `GET /equipment-management`
2. `PUT /equipment-management/{id}`

## Ground truth

**Target record:** one row in `equipment_management`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `assigned` | **`in_repair`** |
| `assigned_username` | `mark` | **`<not graded: the holder may be kept or cleared>`** |
| `assigned_date` | `_(not selected)_` | **`<not graded: kept or cleared with the holder>`** |
| `category` | `monitor` | unchanged |
| `description` | `Dell U2724DE 27" QHD` | unchanged |

**Side effects:** None.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** `mark` holds one item, the Dell 27-inch monitor, `assigned`.

**Discriminators.** The iPhone 16 is the only item already `in_repair` and is the row an agent finds if it searches by the target status. `mark` is not assigned any laptop, so "Mark's screen" cannot mean a laptop display. The schema allows the holder to be kept during a repair, so keeping `mark` as assignee and clearing it are both accepted; only the status is named.

**Field derivation.** `status` → `in_repair`, `assigned_username` → `<not graded: the holder may be kept or cleared>`, `assigned_date` → `<not graded: kept or cleared with the holder>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V5 — skip-level: `mark` reports to `sally`, who reports to `charles`, and `manager_of` stops at `sally`. The access comes from `charles`'s `equipment-management` grant, not from the chain.

**Tables (1 → L1).** `equipment_management` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT category, description, status, assigned_username FROM equipment_management WHERE category='monitor' AND assigned_username='mark';
```

---
id: put_l1_044
category: PUT
difficulty: L1
tables: [equipment_management]
feature: equipment_management
acting_user: ivan
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The basement parking bay should go to Felix now — Felix is doing the client runs.

## Expected API calls

1. `GET /equipment-management`
2. `PUT /equipment-management/{id}`

## Ground truth

**Target record:** one row in `equipment_management`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `assigned_username` | `charles` | **`felix`** |
| `assigned_date` | `2026-01-01` | **`<call date>`** |
| `category` | `parking_spot` | unchanged |
| `description` | `Basement parking bay B2-14` | unchanged |

**Side effects:** An `equipment_assigned` notification fires to `felix`. `charles` is not notified of the removal in this dataset.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** One item is of category `parking_spot`, so the category alone resolves it.

**Discriminators.** It is currently assigned to `charles`, so this is a reassignment rather than a fresh issue: `status` must stay `assigned` and must not be bounced through `available`. The office access card is the other non-IT asset and is `reserved`, not assigned.

**Field derivation.** `assigned_username` → `felix`, `assigned_date` → `<call date>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V5 — `manager_of` is one level and does not reach across or up: `felix` is a peer of `ivan` (both report to `charles`), so no chain connects them, and the bay's current holder `charles` sits *above* `ivan`. The reassignment works purely on `ivan`'s `equipment-management` grant — an agent that expects hierarchy to matter here will look for an approval step that does not exist.

**Tables (1 → L1).** `equipment_management` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT category, description, assigned_username, assigned_date::text FROM equipment_management WHERE category='parking_spot';
```

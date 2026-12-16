---
id: put_l1_080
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

Apple extended the warranty on the engineering MacBook Pro to 15 January 2030 — update the register.

## Expected API calls

1. `GET /equipment-management`
2. `PUT /equipment-management/{id}`

## Ground truth

**Target record:** one row in `equipment_management`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `warranty_expiry` | `2029-01-15` | **`2030-01-15`** |
| `description` | `MacBook Pro 14" M4, 32GB / 1TB — engineering standard build` | unchanged |
| `serial_number` | `SYNC7X2LMN01` | unchanged |
| `assigned_username` | `steve` | unchanged |

**Side effects:** None.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** One laptop is a MacBook Pro — the engineering standard build assigned to `steve`.

**Discriminators.** The two MacBook Airs share the same 2028 and 2029 warranty pattern and are the near-misses for "the MacBook". `quinn`'s general office build was bought on the same day and has the same 2029-01-15 expiry, so matching on the date alone would hit two rows. The assignee must not change.

**Field derivation.** `warranty_expiry` → `2030-01-15`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT description, serial_number, warranty_expiry::text, assigned_username FROM equipment_management WHERE description ILIKE '%MacBook Pro%';
```

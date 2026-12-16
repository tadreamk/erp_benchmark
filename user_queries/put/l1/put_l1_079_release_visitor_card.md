---
id: put_l1_079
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

We no longer need to hold the visitor access card aside — put it back in the available pool.

## Expected API calls

1. `GET /equipment-management`
2. `PUT /equipment-management/{id}`

## Ground truth

**Target record:** one row in `equipment_management`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `reserved` | **`available`** |
| `category` | `key` | unchanged |
| `description` | `Office main-door access card — visitor pool card 03` | unchanged |
| `assigned_username` | `NULL` | unchanged |

**Side effects:** None.

`equipment_management` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** The only `key` item is visitor pool card 03, and it is `reserved`.

**Discriminators.** The spare MacBook Air is already `available` and is the near-miss for "the available pool". The parking bay is the other non-device item and is `assigned` to `charles`, not reserved. The card has no assignee, so there is nobody to clear.

**Field derivation.** `status` → `available`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT category, description, status, coalesce(assigned_username,'NULL') AS assigned_username FROM equipment_management WHERE category='key';
```

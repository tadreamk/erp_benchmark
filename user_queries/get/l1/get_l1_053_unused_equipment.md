---
id: get_l1_053
category: GET
difficulty: L1
tables: [equipment_management]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What equipment is sitting unused that we could hand to a new starter?

## Expected API calls

1. `GET /equipment-management`

## Ground truth

1 row(s). Ordered by `description`.

| category | description |
|---|---|
| laptop | MacBook Air 13" M3, 16GB / 256GB — spare pool |

## Reasoning

**Resolution path.** `available` is the `EquipmentStatusEnum` member for stock that is free to issue.

**Discriminators.** Three unassigned items are not issuable and are the traps. The visitor access card is `reserved` — spoken for. The on-call iPhone 16 is `in_repair`, and the Aeron chair is `retired`. All three have a null `assigned_username`, so an agent that filters on "no holder" instead of on status offers them to a new starter. The lost iPhone 15 is the fourth null-holder row and is gone entirely.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT category, description FROM equipment_management WHERE status='available' ORDER BY description;
```

---
id: get_l1_078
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

How much did we originally pay for the equipment we have written off as lost or retired?

## Expected API calls

1. `GET /equipment-management`

## Ground truth

1 row(s). Single aggregate row.

| written_off_value | items |
|---|---|
| 15700.00 | 2 |

## Reasoning

**Resolution path.** Sum `purchase_price` over the two written-off statuses.

**Discriminators.** Two items qualify: the lost iPhone 15 (5,900) and the retired Aeron chair (9,800). The iPhone 16 is `in_repair`, not written off, and the visitor access card is `reserved`. Including `in_repair` adds 6,800 that is still a working asset.

**Visibility.** V7 in-domain.

**Tables (1 → L1).** `equipment_management` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT sum(purchase_price)::text AS written_off_value, count(*)::text AS items FROM equipment_management WHERE status IN ('lost','retired');
```

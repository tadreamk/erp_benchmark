---
id: get_l1_077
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

Which equipment still in service has a warranty that runs out before the end of 2027?

## Expected API calls

1. `GET /equipment-management`

## Ground truth

1 row(s). Ordered by `warranty_expiry`.

| description | warranty_expiry |
|---|---|
| iPhone 16, 128GB — on-call handset | 2027-11-02 |

## Reasoning

**Resolution path.** Two conditions: a warranty date before 2028, and a status that still counts as in service — `lost` and `retired` items are out of service.

**Discriminators.** The lost `iPhone 15` has a warranty to 2027-04-18 and is the trap: its date qualifies but it is no longer in service. The spare MacBook Air M3 expires 2028-06-10, just outside the window. The Aeron chair, the parking bay, the access card and the software licence have no warranty date at all, and a null is not "before 2027".

**Visibility.** V7 in-domain — `ivan` heads IT and holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT description, warranty_expiry::text FROM equipment_management WHERE warranty_expiry < DATE '2028-01-01' AND status NOT IN ('lost','retired') ORDER BY warranty_expiry;
```

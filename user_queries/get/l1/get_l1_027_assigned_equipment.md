---
id: get_l1_027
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

What equipment is currently out with staff?

## Expected API calls

1. `GET /equipment-management`

## Ground truth

5 row(s). Ordered by `assigned_username`.

| description | assigned_username |
|---|---|
| Basement parking bay B2-14 | charles |
| Analytics platform — annual site licence | ivan |
| Dell U2724DE 27" QHD | mark |
| MacBook Air 13" M4, 16GB / 512GB — general office build | quinn |
| MacBook Pro 14" M4, 32GB / 1TB — engineering standard build | steve |

## Reasoning

**Resolution path.** `assigned` is the `EquipmentStatusEnum` member for items issued to a person; `assigned_username` is populated as a consequence.

**Discriminators.** `reserved` is the near-miss — the visitor access card is spoken for but not issued. The `lost` iPhone also has no holder despite once being out with someone.

**Visibility.** V7 in-domain — `ivan` is Head of IT and holds `equipment-management`.

**Tables (1 → L1).** `equipment_management` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT description, assigned_username FROM equipment_management WHERE status='assigned' ORDER BY assigned_username;
```

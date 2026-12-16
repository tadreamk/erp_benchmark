---
id: get_l2_007
category: GET
difficulty: L2
tables: [equipment_management, employees]
feature: equipment_management
acting_user: ivan
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who is holding company equipment, and what?

## Expected API calls

1. `GET /equipment-management`
2. `GET /employees`

## Ground truth

5 row(s). Ordered by `preferred_name`.

| preferred_name | category | description |
|---|---|---|
| CHAN Kar Lok Charles | parking_spot | Basement parking bay B2-14 |
| HO Chi Wai Ivan | software | Analytics platform — annual site licence |
| KWOK Hiu Tung Mark | monitor | Dell U2724DE 27" QHD |
| TAM Hoi Ying Quinn | laptop | MacBook Air 13" M4, 16GB / 512GB — general office build |
| YIP Tsz Hin Steve | laptop | MacBook Pro 14" M4, 32GB / 1TB — engineering standard build |

## Reasoning

**Resolution path.** The equipment row carries only a username; the display name comes from `employees`.

**Discriminators.** `reserved` items have no holder and must not appear — the visitor access card is spoken for but unissued. The `lost` iPhone also has a null assignee despite once being out with someone. An agent that filters on `assigned_username IS NOT NULL` instead of on status gets the same rows here, but would break the moment a returned item kept its last holder.

**Visibility.** V7 in-domain — `ivan` holds `equipment-management`.

**Tables (2 → L2).** `equipment_management` supplies the assets and the status filter; `employees` resolves the username to a person.

## Verification SQL

```sql
SELECT e.preferred_name, q.category, q.description FROM equipment_management q JOIN employees e ON e.username=q.assigned_username WHERE q.status='assigned' ORDER BY e.preferred_name;
```

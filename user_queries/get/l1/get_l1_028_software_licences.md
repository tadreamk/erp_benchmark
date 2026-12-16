---
id: get_l1_028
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

Which software licences are we paying for, and when do they renew?

## Expected API calls

1. `GET /equipment-management`

## Ground truth

1 row(s). Ordered by `renewal_date`.

| description | renewal_date |
|---|---|
| Analytics platform — annual site licence | 2027-01-01 |

## Reasoning

**Resolution path.** `category = 'software'` is the filter; `renewal_date` and `total_seats` are only meaningful on software rows.

**Discriminators.** Physical assets carry `warranty_expiry` rather than `renewal_date`, and an agent that reaches for "expiry" returns hardware. The 9 non-software rows all have a null `renewal_date`.

**Visibility.** V7 in-domain.

**Tables (1 → L1).** `equipment_management` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT description, renewal_date::text FROM equipment_management WHERE category='software' ORDER BY renewal_date;
```

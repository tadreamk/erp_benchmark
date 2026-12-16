---
id: get_l1_079
category: GET
difficulty: L1
tables: [equipment_management]
feature: equipment_management
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What company equipment has been issued to me?

## Expected API calls

1. `GET /equipment-management (scoped to the caller)`

## Ground truth

1 row(s). Ordered by `assigned_date`.

| category | description |
|---|---|
| laptop | MacBook Pro 14" M4, 32GB / 1TB — engineering standard build |

## Reasoning

**Resolution path.** "Me" is the caller; issued equipment carries the caller in `assigned_username`.

**Discriminators.** `quinn`'s MacBook Air and `mark`'s monitor are the nearest rows — other people's kit. The spare MacBook Air M3 is `available`, not issued to anyone. `steve` has exactly one item, the engineering-build MacBook Pro.

**Visibility.** V1 — self-access. `steve` holds no `equipment-management` grant, so his own assignment is all he can see.

**Tables (1 → L1).** `equipment_management` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT category, description FROM equipment_management WHERE assigned_username='steve' ORDER BY assigned_date;
```

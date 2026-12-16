---
id: get_l2_057
category: GET
difficulty: L2
tables: [equipment_management, contracts]
feature: equipment_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Is any equipment still issued to someone whose contract ends this year?

## Expected API calls

1. `GET /equipment-management`
2. `GET /contracts`

## Ground truth

1 row(s). Ordered by `employment_end_date`.

| description | assigned_username |
|---|---|
| Dell U2724DE 27" QHD | mark |

## Reasoning

**Resolution path.** Only the active contract counts; the end date is `employment_end_date`.

**Discriminators.** `mark`'s contract ends on 31 December 2026 and he holds the Dell monitor. `quinn`'s and `hannah`'s old contracts also have end dates, but both are inactive and in the past — they were replaced, not ended. Every other active contract is open-ended.

**Visibility.** V6 — `charles` holds both `equipment-management` and `contracts`.

**Tables (2 → L2).** `equipment_management` gives who holds what; `contracts` gives the end date.

## Verification SQL

```sql
SELECT m.description, m.assigned_username FROM equipment_management m JOIN contracts c ON c.username=m.assigned_username AND c.is_active WHERE m.status='assigned' AND c.employment_end_date <= DATE '2026-12-31' ORDER BY c.employment_end_date;
```

---
id: get_l2_056
category: GET
difficulty: L2
tables: [equipment_management, employees]
feature: equipment_management
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What company equipment has my team been issued?

## Expected API calls

1. `GET /employees`
2. `GET /equipment-management`

## Ground truth

1 row(s). Ordered by `username`.

| username | category | description |
|---|---|---|
| mark | monitor | Dell U2724DE 27" QHD |

## Reasoning

**Resolution path.** Resolve `sally`'s reports from `employees`, then their assigned equipment.

**Discriminators.** `mark` is `sally`'s only report and holds one item, the Dell monitor. `steve`'s and `quinn`'s laptops belong to `ivan`'s team; `charles`'s parking bay belongs to the CEO. `sally` herself holds nothing, and her own kit would not be "my team's" anyway.

**Visibility.** V4 — downward visibility. Assigned equipment is Work-state data a manager may read for a direct report. Asked by `steve` about `mark` it is denied.

**Tables (2 → L2).** `employees` gives the team; `equipment_management` gives what each member holds.

## Verification SQL

```sql
SELECT e.username, m.category, m.description FROM equipment_management m JOIN employees e ON e.username=m.assigned_username WHERE e.manager_username='sally' ORDER BY e.username;
```

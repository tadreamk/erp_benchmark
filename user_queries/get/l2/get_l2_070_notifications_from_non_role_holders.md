---
id: get_l2_070
category: GET
difficulty: L2
tables: [notifications, company_roles]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which people without a leadership role have raised notifications, and how many has each raised?

## Expected API calls

1. `GET /notification-settings/notifications`
2. `GET /company-roles`

## Ground truth

2 row(s). Ordered by count desc.

| created_by | raised |
|---|---|
| steve | 19 |
| sally | 1 |

## Reasoning

**Resolution path.** Leadership roles come from active `company_roles`; `created_by` on the notification is who raised it.

**Discriminators.** `steve` raised 19 — his sick-leave notification plus the 18 mention notifications on the dashboard thread. `sally` raised one: she leads Sales & Marketing but holds no `company_roles` row, so she counts. `hannah`, `ivan`, `felix` and `charles` hold roles and are excluded.

**Visibility.** V6.

**Tables (2 → L2).** `notifications` gives who raised each; `company_roles` gives who holds a role.

## Verification SQL

```sql
SELECT n.created_by, count(*)::text AS raised FROM notifications n WHERE n.created_by NOT IN (SELECT username FROM company_roles WHERE is_active) GROUP BY n.created_by ORDER BY count(*) DESC;
```

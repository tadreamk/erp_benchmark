---
id: get_l3_057
category: GET
difficulty: L3
tables: [notification_recipients, notifications, employees, company_roles]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which leadership role holders have unread notifications, and what are they about?

## Expected API calls

1. `GET /notification-settings/notifications`
2. `GET /employees`
3. `GET /company-roles`

## Ground truth

5 row(s). Ordered by name, then notification date.

| preferred_name | title |
|---|---|
| CHAN Kar Lok Charles | Leave request submitted |
| HO Chi Wai Ivan | New job application |
| HO Chi Wai Ivan | Leave request submitted |
| LEE Chun Kit Felix | Licence renewal due |
| WONG Sze Man Hannah | Exercise scored |

## Reasoning

**Resolution path.** Unread recipient rows → notification title → person → roles (aggregated, since `hannah` holds two).

**Discriminators.** `quinn`'s 18 unread rows are excluded — she holds no role. `felix`'s licence reminder is dismissed but still unread, so it counts. `hannah` appears once per notification, not once per role.

**Visibility.** V6.

**Tables (4 → L3).** `notification_recipients` gives unread rows, `notifications` the title, `employees` the name, `company_roles` the role filter.

## Verification SQL

```sql
SELECT e.preferred_name, n.title FROM notification_recipients nr JOIN notifications n ON n.id=nr.notification_id JOIN employees e ON e.username=nr.username JOIN company_roles r ON r.username=e.username AND r.is_active WHERE NOT nr.is_read GROUP BY e.preferred_name, n.title, n.created_at ORDER BY e.preferred_name, n.created_at;
```

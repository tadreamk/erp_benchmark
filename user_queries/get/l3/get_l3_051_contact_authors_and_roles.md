---
id: get_l3_051
category: GET
difficulty: L3
tables: [customers, employees, contracts, company_roles]
feature: customer_profile_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each live customer contact, who added it, what is that person's job title, and do they hold a leadership role?

## Expected API calls

1. `GET /customer-management/customers`
2. `GET /employees`
3. `GET /contracts`
4. `GET /company-roles`

## Ground truth

7 row(s). Ordered by `company_name`.

| company_name | added_by | position | leadership_role |
|---|---|---|---|
| Harbour Group Holdings | CHAN Kar Lok Charles | Chief Executive Officer | ceo |
| Kowloon Medical Group | CHAN Kar Lok Charles | Chief Executive Officer | ceo |
| Lion Rock Fintech | HO Chi Wai Ivan | Head of Information Technology | head_of_it |
| Pearl Delta Manufacturing | CHOW Ka Ho Sally | Head of Sales & Marketing | — |
| Sakura Trading KK | CHAN Kar Lok Charles | Chief Executive Officer | ceo |
| Star Ferry Logistics | CHOW Ka Ho Sally | Head of Sales & Marketing | — |
| Victoria Retail Partners | LEE Chun Kit Felix | Finance Manager | head_of_finance |

## Reasoning

**Resolution path.** Contact → author (`created_by`) → name in `employees` → job title on the **active** contract → leadership role, left-joined because not everyone has one.

**Discriminators.** `sally` added two contacts and holds no `company_roles` row — an inner join on roles drops both. `Former Client Ltd` is deactivated and excluded. `hannah`'s superseded HR Executive contract is inactive; she added no contacts, but joining contracts without `is_active` would double any author with two contracts.

**Visibility.** V6 — `charles` holds every grant involved.

**Tables (4 → L3).** `customers` gives the contact and author, `employees` the name, `contracts` the job title, `company_roles` the leadership role.

## Verification SQL

```sql
SELECT cu.company_name, e.preferred_name AS added_by, c.position, coalesce(string_agg(r.role_title, ', ' ORDER BY r.role_title),'—') AS leadership_role FROM customers cu JOIN employees e ON e.username=cu.created_by JOIN contracts c ON c.username=e.username AND c.is_active LEFT JOIN company_roles r ON r.username=e.username AND r.is_active WHERE cu.is_active GROUP BY cu.company_name, e.preferred_name, c.position ORDER BY cu.company_name;
```

---
id: get_l2_055
category: GET
difficulty: L2
tables: [customers, employees]
feature: customer_profile_management
acting_user: sally
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which live customer contacts were added by someone outside my sales team?

## Expected API calls

1. `GET /customer-management/customers`
2. `GET /employees`

## Ground truth

5 row(s). Ordered by `created_by`, then `company_name`.

| first_name | last_name |
|---|---|
| Wai Kin | LO |
| Siu Fung | CHENG |
| Aiko | TANAKA |
| Mei Chu | LAM |
| Ho Ming | TANG |

## Reasoning

**Resolution path.** "My sales team" is `sally` plus the people who report to her (`mark`); the team comes from `employees.manager_username`, the authorship from `customers.created_by`.

**Discriminators.** `sally`'s own two live contacts are excluded, and `mark` has added none. `Former Client Ltd` was added by `sally` and is deactivated anyway. Five contacts remain, three of them added by `charles` — an agent that only excludes `sally` by name still gets this right, but one that reads "sales team" as everyone with a sales-sounding source (`Referral`, `Conference`) does not.

**Visibility.** V7 in-domain — `sally` holds `customer-management`; the employee directory is Open tier.

**Tables (2 → L2).** `customers` supplies the contacts and their author; `employees` supplies the reporting line that defines the team.

## Verification SQL

```sql
SELECT c.first_name, c.last_name FROM customers c JOIN employees e ON e.username=c.created_by WHERE c.is_active AND e.username <> 'sally' AND coalesce(e.manager_username,'') <> 'sally' ORDER BY c.created_by, c.company_name;
```

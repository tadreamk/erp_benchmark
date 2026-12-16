---
id: get_l1_073
category: GET
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: sally
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which of our live customer contacts have no company website on file?

## Expected API calls

1. `GET /customer-management/customers`

## Ground truth

1 row(s). Ordered by `last_name`.

| first_name | last_name |
|---|---|
| Chun Yin | NG |

## Reasoning

**Resolution path.** A null check on `website`, restricted to active contacts.

**Discriminators.** Two contacts have no website: `Star Ferry Logistics` and `Former Client Ltd`. The second is deactivated — the company dissolved in 2025 — so it is not a live gap to fill. `Victoria Retail Partners` has no LinkedIn and no note but does have a website, so it is the near-miss for an agent that tests the wrong empty column.

**Visibility.** V7 in-domain — the CRM is `sally`'s area.

**Tables (1 → L1).** `customers` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT first_name, last_name FROM customers WHERE website IS NULL AND is_active ORDER BY last_name;
```

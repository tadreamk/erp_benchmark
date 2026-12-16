---
id: get_l1_074
category: GET
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many live customer contacts do we have in each industry?

## Expected API calls

1. `GET /customer-management/customers`

## Ground truth

6 row(s). Ordered by count desc, then `industry`.

| industry | contacts |
|---|---|
| Logistics | 2 |
| Financial Services | 1 |
| Healthcare | 1 |
| Manufacturing | 1 |
| Retail | 1 |
| Trading | 1 |

## Reasoning

**Resolution path.** Group the active contacts by `industry` and count.

**Discriminators.** Logistics is the only industry with two contacts (`Harbour Group Holdings` and `Star Ferry Logistics`). Construction must not appear at all: its only contact, `Former Client Ltd`, is deactivated. Counting every row puts Construction on the list with one contact.

**Visibility.** V6 — `charles` holds every grant.

**Tables (1 → L1).** `customers` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT industry, count(*)::text AS contacts FROM customers WHERE is_active GROUP BY industry ORDER BY count(*) DESC, industry;
```

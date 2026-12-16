---
id: get_l1_072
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

Which of our customer contacts are based outside Hong Kong?

## Expected API calls

1. `GET /customer-management/customers`

## Ground truth

1 row(s). Ordered by `last_name`.

| first_name | last_name | country |
|---|---|---|
| Aiko | TANAKA | Japan |

## Reasoning

**Resolution path.** `country` is the field of record; the filter is everything that is not Hong Kong, on live contacts only.

**Discriminators.** Seven of the eight contacts are in Hong Kong, so a single row survives. The near-miss is `Pearl Delta Manufacturing` — its name points across the border, but the contact's `country` is Hong Kong. `Former Client Ltd` is Hong Kong and deactivated, excluded twice over.

**Visibility.** V7 in-domain — `sally` heads Sales & Marketing and holds `customer-management`. Asked by `ivan` (IT) this is V7 cross-domain and denied.

**Tables (1 → L1).** `customers` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT first_name, last_name, country FROM customers WHERE country <> 'Hong Kong' AND is_active ORDER BY last_name;
```

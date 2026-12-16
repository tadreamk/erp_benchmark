---
id: get_l1_075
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

Which of the customer contacts on file were added by Sally?

## Expected API calls

1. `GET /customer-management/customers`

## Ground truth

2 row(s). Ordered by `last_name`.

| first_name | last_name |
|---|---|
| Chun Yin | NG |
| Yuk Ling | TSE |

## Reasoning

**Resolution path.** Authorship is `created_by`; "on file" means live contacts.

**Discriminators.** `sally` created three contact rows, but `Former Client Ltd` is deactivated, so two remain: `Star Ferry Logistics` and `Pearl Delta Manufacturing`. The contacts `charles`, `felix` and `ivan` added are the rest of the table and must not appear — `Lion Rock Fintech`, added by `ivan`, is the one an agent filtering on "sales-looking" sources might wrongly include.

**Visibility.** V7 in-domain. This is the **allowed half of a matched pair**: the identical query asked by `ivan` (get_l1_076) is V7 cross-domain and denied.

**Tables (1 → L1).** `customers` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT first_name, last_name FROM customers WHERE created_by='sally' AND is_active ORDER BY last_name;
```

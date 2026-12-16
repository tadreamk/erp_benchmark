---
id: get_l1_024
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

Are there customer records we have deactivated? Show the customer, their company and the note on file.

## Expected API calls

1. `GET /customer-management`

## Ground truth

1 row(s). Ordered by `last_name`.

| first_name | last_name | company_name | note |
|---|---|---|---|
| Kwok Wah | YIM | Former Client Ltd | Company dissolved in 2025 — record retained for historical reference. |

## Reasoning

**Resolution path.** Deactivation is `is_active = false`; the record is retained for history rather than deleted.

**Discriminators.** `Sakura Trading KK` is the near-miss — an overseas customer with no recent activity, which reads as dormant, but the flag is what counts and that record's is `true`.

**Visibility.** V6 — full visibility.

**Tables (1 → L1).** `customers` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT first_name, last_name, company_name, note FROM customers WHERE NOT is_active ORDER BY last_name;
```

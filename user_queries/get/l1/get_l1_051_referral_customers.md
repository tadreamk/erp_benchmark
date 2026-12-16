---
id: get_l1_051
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

Which customers came to us by referral?

## Expected API calls

1. `GET /customer-management`

## Ground truth

2 row(s). Ordered by `company_name`.

| first_name | last_name |
|---|---|
| Wai Kin | LO |
| Mei Chu | LAM |

## Reasoning

**Resolution path.** `source` records how the customer reached us; `Referral` is one of four values (`Inbound`, `Outbound`, `Conference`, `Referral`). Only live customer records count.

**Discriminators.** `Former Client Ltd` (`YIM Kwok Wah`) is also a referral but is `is_active = false` — a deactivated record kept for history — and must not appear. The five remaining customers came in through other channels; `Sakura Trading KK` and `Pearl Delta Manufacturing` arrived via `Conference`, the source most easily confused with a personal introduction.

**Visibility.** V7 in-domain — `sally` heads Sales & Marketing and holds `customer-management`. Asked by `mark`, who holds no grant at all, the identical query is V8 and denied (get_l1_052).

**Tables (1 → L1).** `customers` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT first_name, last_name FROM customers WHERE source='Referral' AND is_active ORDER BY company_name;
```

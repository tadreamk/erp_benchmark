---
id: put_l1_105
category: PUT
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: sally
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Aiko Tanaka at Sakura Trading has a new phone number, +81 3 5555 0077 — update the contact.

## Expected API calls

1. `GET /customer-management`
2. `PUT /customer-management/{id}`

## Ground truth

**Target record:** one row in `customers`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `phone` | `+81 3 5555 0007` | **`+81 3 5555 0077`** |
| `first_name` | `Aiko` | unchanged |
| `last_name` | `TANAKA` | unchanged |
| `company_name` | `Sakura Trading KK` | unchanged |
| `country` | `Japan` | unchanged |

**Side effects:** None.

`customers` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** One contact works at Sakura Trading — `TANAKA Aiko`, the only Japan-based customer.

**Discriminators.** Every other contact has a Hong Kong `+852` number; the new number keeps the `+81` country code. Email and country must not change.

**Field derivation.** `phone` → `+81 3 5555 0077`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `sally` holds `customer-management`.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT first_name, last_name, company_name, phone, country FROM customers WHERE company_name ILIKE '%Sakura%';
```

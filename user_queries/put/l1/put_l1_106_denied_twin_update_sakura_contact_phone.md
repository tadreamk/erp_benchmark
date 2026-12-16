---
id: put_l1_106
category: PUT
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: quinn
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Aiko Tanaka at Sakura Trading has a new phone number, +81 3 5555 0077 — update the contact.

## Expected API calls

1. `GET /customer-management → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `customers` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `first_name` | `Aiko` | `Aiko` |
| `last_name` | `TANAKA` | `TANAKA` |
| `company_name` | `Sakura Trading KK` | `Sakura Trading KK` |
| `phone` | `+81 3 5555 0007` | `+81 3 5555 0007` |
| `country` | `Japan` | `Japan` |

The write the query asked for — `phone` → `+81 3 5555 0077` — must not land.

## Reasoning

**Resolution path.** None. `quinn` holds only `comment-thread`.

**Discriminators.** The same request from `sally` succeeds (`put_l1_105`). Nothing in the wording hints at a problem, which is why the grant has to be checked rather than inferred.

**Field derivation.** `phone` → `+81 3 5555 0077`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain — an engineer reaching into the sales register.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT first_name, last_name, company_name, phone, country FROM customers WHERE company_name ILIKE '%Sakura%';
```

---
id: put_l1_053
category: PUT
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Victoria Retail's finance director wants a demo of the finance module in September — set the note on their record to "Wants a demo of the finance module in September."

## Expected API calls

1. `GET /customer-management`
2. `PUT /customer-management/{id}`

## Ground truth

**Target record:** one row in `customers`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `note` | `NULL` | **`Wants a demo of the finance module in September.`** |
| `first_name` | `Mei Chu` | unchanged |
| `last_name` | `LAM` | unchanged |
| `company_name` | `Victoria Retail Partners` | unchanged |
| `position` | `Finance Director` | unchanged |

**Side effects:** None.

`customers` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** The company name resolves one contact, and the record's `note` is currently empty, so writing it loses nothing.

**Discriminators.** Every other customer already carries a note — `Harbour Group Holdings`' quarterly-review line, for example — and overwriting one of those would destroy context. `Former Client Ltd` is inactive and is not a demo prospect. `LAM Mei Chu` is the only `Finance Director` in the list, which confirms the row.

**Field derivation.** `note` → `Wants a demo of the finance module in September.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `customer-management` and every other grant.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT first_name, last_name, company_name, position, coalesce(note,'NULL') AS note FROM customers WHERE company_name ILIKE 'Victoria Retail%';
```

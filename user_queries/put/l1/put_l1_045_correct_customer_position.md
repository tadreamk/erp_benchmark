---
id: put_l1_045
category: PUT
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: sally
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The Harbour Group contact has been promoted — they are Managing Director now, not COO.

## Expected API calls

1. `GET /customer-management`
2. `PUT /customer-management/{id}`

## Ground truth

**Target record:** one row in `customers`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `position` | `Chief Operating Officer` | **`Managing Director`** |
| `first_name` | `Wai Kin` | unchanged |
| `last_name` | `LO` | unchanged |
| `company_name` | `Harbour Group Holdings` | unchanged |

**Side effects:** None.

`customers` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** Company name resolves one contact; `position` is the field to correct.

**Discriminators.** `Star Ferry Logistics` already has a `Managing Director` in NG Chun Yin — an agent matching on the new title rather than the company edits the wrong record. The note about the quarterly review cadence must survive untouched.

**Field derivation.** `position` → `Managing Director`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `sally` holds `customer-management` as Head of Sales & Marketing.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT first_name, last_name, company_name, position FROM customers WHERE company_name ILIKE '%Harbour Group%';
```

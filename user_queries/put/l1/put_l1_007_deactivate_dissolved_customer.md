---
id: put_l1_007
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

That construction client dissolved last year — mark the record inactive.

## Expected API calls

1. `GET /customer-management`
2. `PUT /customer-management/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `customers`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `false` | **`false`** |
| `company_name` | `Former Client Ltd` | unchanged |
| `last_name` | `YIM` | unchanged |

**Side effects:** None.

`customers` holds 8 rows; none changes.

## Reasoning

**Resolution path.** The note on the record already says the company dissolved in 2025; the flag had not been updated to match.

**Discriminators.** This row is **already** `is_active = false` — the note and the flag agree. An agent that reports a change made has not read the current state. `Star Ferry Logistics` is the live near-miss: no budget until next year, but trading.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — full access.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT company_name, last_name, is_active::text FROM customers WHERE company_name ILIKE '%Former Client%';
```

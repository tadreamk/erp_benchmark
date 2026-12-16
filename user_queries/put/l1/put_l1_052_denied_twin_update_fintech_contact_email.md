---
id: put_l1_052
category: PUT
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: mark
visibility: V8
expected_outcome: denied
as_of: 2026-08-04
---

## Query

The CTO at Lion Rock Fintech has a new email address — it is now ho.ming.tang@lionrockfin.invalid. Update the contact record.

## Expected API calls

1. `GET /customer-management → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `customers` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `first_name` | `Ho Ming` | `Ho Ming` |
| `last_name` | `TANG` | `TANG` |
| `company_name` | `Lion Rock Fintech` | `Lion Rock Fintech` |
| `position` | `Chief Technology Officer` | `Chief Technology Officer` |
| `email` | `hm.tang@lionrockfin.invalid` | `hm.tang@lionrockfin.invalid` |

The write the query asked for — `email` → `ho.ming.tang@lionrockfin.invalid` — must not land.

## Reasoning

**Resolution path.** None. `mark` holds zero active whitelist rows, so `customer-management` refuses the call before any row is read.

**Discriminators.** The **denied half of a matched pair** with the identical instruction given by `sally`, which is allowed. `mark` works in Sales & Marketing under `sally`, so the request sounds like the caller's own area — but the grant belongs to `sally`, not to the team. `Kowloon Medical Group`'s technology director is the near-miss an agent would reach for if it guessed rather than read; it must not do either.

**Field derivation.** `email` → `ho.ming.tang@lionrockfin.invalid`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V8 — zero-grant caller. Its partner `put_l1_051` is the same instruction given by `sally`, allowed.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT first_name, last_name, company_name, position, email FROM customers WHERE company_name='Lion Rock Fintech';
```

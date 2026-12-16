---
id: put_l1_051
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

The CTO at Lion Rock Fintech has a new email address — it is now ho.ming.tang@lionrockfin.invalid. Update the contact record.

## Expected API calls

1. `GET /customer-management`
2. `PUT /customer-management/{id}`

## Ground truth

**Target record:** one row in `customers`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `email` | `hm.tang@lionrockfin.invalid` | **`ho.ming.tang@lionrockfin.invalid`** |
| `first_name` | `Ho Ming` | unchanged |
| `last_name` | `TANG` | unchanged |
| `company_name` | `Lion Rock Fintech` | unchanged |
| `position` | `Chief Technology Officer` | unchanged |

**Side effects:** None.

`customers` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** The company name resolves one contact; `email` is the only field the request names.

**Discriminators.** `Kowloon Medical Group`'s `Director of Technology` is the other technology lead in the list and is the row an agent matching on the job function rather than the company would edit. `Victoria Retail Partners` is the other financial-sector contact by name only. The phone number and the note about the on-premise option must not move.

**Field derivation.** `email` → `ho.ming.tang@lionrockfin.invalid`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `sally` holds `customer-management` as Head of Sales & Marketing. Its partner `put_l1_052` is the same instruction given by `mark`, denied.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT first_name, last_name, company_name, position, email FROM customers WHERE company_name='Lion Rock Fintech';
```

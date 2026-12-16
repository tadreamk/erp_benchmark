---
id: put_l1_108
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

Our contact at Kowloon Medical Group has a new title — Director of Digital Health. Update it.

## Expected API calls

1. `GET /customer-management`
2. `PUT /customer-management/{id}`

## Ground truth

**Target record:** one row in `customers`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `position` | `Director of Technology` | **`Director of Digital Health`** |
| `title` | `Dr` | unchanged |
| `first_name` | `Siu Fung` | unchanged |
| `last_name` | `CHENG` | unchanged |
| `company_name` | `Kowloon Medical Group` | unchanged |

**Side effects:** None.

`customers` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** One contact works at Kowloon Medical Group, `CHENG Siu Fung`, currently Director of Technology.

**Discriminators.** "Title" here means the job title, held in `position`. The `title` column holds the honorific `Dr` and must not change. `Lion Rock Fintech`'s contact is the other technology lead and is not the subject.

**Field derivation.** `position` → `Director of Digital Health`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `sally` holds `customer-management`.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, first_name, last_name, company_name, position FROM customers WHERE company_name ILIKE '%Kowloon Medical%';
```

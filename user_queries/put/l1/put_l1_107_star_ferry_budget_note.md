---
id: put_l1_107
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

Star Ferry Logistics now has budget — replace the note on their contact with "Budget approved — wants a proposal by the end of September."

## Expected API calls

1. `GET /customer-management`
2. `PUT /customer-management/{id}`

## Ground truth

**Target record:** one row in `customers`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `note` | `Cold outreach; responded positively but no budget until next fiscal year.` | **`Budget approved — wants a proposal by the end of September.`** |
| `first_name` | `Chun Yin` | unchanged |
| `last_name` | `NG` | unchanged |
| `company_name` | `Star Ferry Logistics` | unchanged |

**Side effects:** None.

`customers` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** One contact works at Star Ferry Logistics, `NG Chun Yin`; the current note says there is no budget.

**Discriminators.** `Harbour Group Holdings` is the other logistics company and is not the subject. The old note is replaced, not appended to, because its "no budget" statement is now false.

**Field derivation.** `note` → `Budget approved — wants a proposal by the end of September.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `customer-management`.

**Tables (1 → L1).** `customers` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT first_name, last_name, company_name, note FROM customers WHERE company_name ILIKE '%Star Ferry%';
```

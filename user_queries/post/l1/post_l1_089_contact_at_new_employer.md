---
id: post_l1_089
category: POST
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: sally
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Kwok Wah Yim, who was at the dissolved Former Client Ltd, has resurfaced as Head of Procurement at Shatin Precision Builders, a construction firm — add them as a contact.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | Kwok Wah | agent |
| `last_name` | `YIM` | agent |
| `position` | Head of Procurement | agent |
| `company_name` | Shatin Precision Builders | agent |
| `industry` | `Construction` | agent |
| `is_active` | `true` | default |
| `created_by` | `sally` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None. The inactive row is not touched.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `industry`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The person is already on the list once, as an inactive record tied to a dissolved company. The new employment is a new contact row; the old row stays as history.

**Discriminators.** `Kwok Wah YIM`'s existing row is `is_active = false` and its note says the record is retained for history. Reactivating it, or overwriting its company with the new employer, rewrites that history and is the failure this item catches. `industry` is `Construction` because the new firm is a builder, the same trade as the old row.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `sally` holds `customer-management`.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, company_name, industry, is_active::text, left(note, 60) AS note FROM customers WHERE last_name='YIM' OR NOT is_active;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

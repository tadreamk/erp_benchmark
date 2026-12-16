---
id: post_l1_015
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

Add a new contact: Desmond Ip, Head of Procurement at Kowloon Bay Industrial in Hong Kong, met at the logistics expo.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | `Desmond` | agent |
| `last_name` | `IP` | agent |
| `position` | Head of Procurement | agent |
| `company_name` | Kowloon Bay Industrial | agent |
| `source` | `Conference` | agent |
| `country` | Hong Kong | agent |
| `is_active` | `true` | default |
| `created_by` | `sally` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `source`, `country`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Met at the logistics expo" maps to the `Conference` source value — the GET shows the vocabulary in use (`Referral`, `Conference`, `Inbound`, `Outbound`).

**Discriminators.** `Pearl Delta Manufacturing`'s contact was also met at the logistics expo, which makes it the row an agent might update instead of creating. The surname convention in this table is upper-case family name, which the GET reveals — `Ip` rather than `IP` is a small but real inconsistency.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `sally` holds `customer-management`.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, company_name, source, is_active::text FROM customers ORDER BY last_name;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

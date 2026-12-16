---
id: post_l1_134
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

Add Daniel Ortiz, Regional Buyer at Manila Harbour Traders in the Philippines — the enquiry came in through our website.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | `Daniel` | agent |
| `last_name` | `ORTIZ` | agent |
| `position` | Regional Buyer | agent |
| `company_name` | Manila Harbour Traders | agent |
| `country` | `Philippines` | agent |
| `source` | `Inbound` | agent |
| `is_active` | `true` | default |
| `created_by` | `sally` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `country`, `source`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A website enquiry is `source = 'Inbound'`; the country is stated in the query.

**Discriminators.** Only `Aiko TANAKA` is outside Hong Kong; copying the `Hong Kong` value most rows carry puts the contact in the wrong country. `Harbour Group Holdings` shares a word with the company name and is a different firm.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `sally` holds `customer-management`.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, company_name, country, source FROM customers ORDER BY country, company_name;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

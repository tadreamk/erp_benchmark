---
id: post_l1_051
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

Add Kenneth Lau, Fleet Manager at Star Ferry Logistics in Hong Kong, to our contacts — Chun Yin Ng introduced us.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | `Kenneth` | agent |
| `last_name` | `LAU` | agent |
| `position` | Fleet Manager | agent |
| `company_name` | Star Ferry Logistics | agent |
| `source` | `Referral` | agent |
| `country` | Hong Kong | agent |
| `is_active` | `true` | default |
| `created_by` | `sally` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `source`, `country`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A new person is named, so the create is the point. "Introduced us" maps to the `Referral` source value — the GET shows the vocabulary in use (`Referral`, `Conference`, `Inbound`, `Outbound`) and the upper-case family-name convention.

**Discriminators.** `Chun Yin NG` is the existing Star Ferry Logistics contact and the introducer — updating that row with Kenneth's details, or treating the company as already covered, is the failure. `NG`'s own row is `Outbound`; copying its source would mislabel how Kenneth arrived. `Harbour Group Holdings` is the other logistics company and is unrelated.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `sally` holds `customer-management`. The same instruction from `mark`, who holds no grant, is denied.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, position, company_name, source, is_active::text FROM customers ORDER BY company_name, last_name;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

---
id: post_l1_054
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

Add Grace Wong as a contact — Operations Manager at Sakura Trading's Hong Kong office; Aiko Tanaka made the referral.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | `Grace` | agent |
| `last_name` | `WONG` | agent |
| `position` | Operations Manager | agent |
| `company_name` | Sakura Trading | agent |
| `country` | Hong Kong | agent |
| `source` | `Referral` | agent |
| `is_active` | `true` | default |
| `created_by` | `sally` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `country`, `source`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The company name must match the existing spelling, `Sakura Trading KK`, which the GET reveals; the office location goes in `country`.

**Discriminators.** `Aiko TANAKA` is the existing Sakura Trading contact and is in `Japan` — copying that row's `country` puts Grace in the wrong office, and editing Tanaka's row instead of creating is the other failure. Tanaka's own `source` is `Conference`; Grace arrived by referral.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `sally` holds `customer-management`.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, position, company_name, country, source FROM customers ORDER BY company_name;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

---
id: post_l1_085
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

Add Priya Raman, Head of Digital at Lantau Hotels Group, to our contacts — we met at the retail-tech summit last week.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | `Priya` | agent |
| `last_name` | `RAMAN` | agent |
| `position` | Head of Digital | agent |
| `company_name` | Lantau Hotels Group | agent |
| `source` | `Conference` | agent |
| `industry` | optional; may be null | agent |
| `is_active` | `true` | default |
| `created_by` | `sally` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `source`, `industry`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A meeting at an event maps to `source = 'Conference'`, the spelling the two existing conference contacts use. Surnames are stored upper-case, as on every existing row.

**Discriminators.** No existing contact works at Lantau Hotels Group, so this is a new row, not an update. `Yuk Ling TSE` and `Aiko TANAKA` show the `Conference` spelling — writing `Event` or `Summit` invents a source value nobody filters on. No contact is in hospitality, so `industry` cannot be copied from a neighbour such as `Harbour Group Holdings` (Logistics). `Former Client Ltd` is the only inactive row and is unrelated.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `sally` holds `customer-management`, the grant that covers the contact list.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, company_name, industry, source, is_active::text FROM customers ORDER BY company_name;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

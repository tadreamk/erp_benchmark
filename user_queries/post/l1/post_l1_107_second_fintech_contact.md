---
id: post_l1_107
category: POST
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add Joyce Ma, Procurement Manager at Lion Rock Fintech, as a second contact there.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | `Joyce` | agent |
| `last_name` | `MA` | agent |
| `position` | Procurement Manager | agent |
| `company_name` | Lion Rock Fintech | agent |
| `industry` | optional; may be null | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `industry`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "A second contact there" means a new row alongside the existing one, with the company spelled as on that row.

**Discriminators.** `Ho Ming TANG` is the existing Lion Rock Fintech contact and stays as is. The industry on that row is `Financial Services`; writing `Fintech` splits the industry filter. Updating `Ho Ming TANG`'s row with the new person's details is the failure.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `customer-management`.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, company_name, industry FROM customers ORDER BY company_name;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

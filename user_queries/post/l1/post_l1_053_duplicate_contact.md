---
id: post_l1_053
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

Add Mei Chu Lam, Finance Director at Victoria Retail Partners, to our contacts.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Nothing to create.** The contact is already on file with the same name, title and company; the response reports the existing row. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | Mei Chu | agent |
| `last_name` | `LAM` | agent |
| `position` | Finance Director | agent |
| `company_name` | Victoria Retail Partners | agent |
| `is_active` | `true` | default |
| `created_by` | `sally` | server |

**Row count:** `customers` stays at 8.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET before the create is the whole item: it shows the person is already on file.

**Discriminators.** `Mei Chu LAM`, Finance Director at `Victoria Retail Partners`, **already exists** and is active — same name, title and company. Creating a second row splits the contact's history in two. The correct response reports the existing contact. `Yim Kwok Wah` at `Former Client Ltd` is the inactive contact and is not relevant here.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `sally` holds `customer-management`.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, position, company_name, is_active::text FROM customers WHERE company_name='Victoria Retail Partners' OR last_name='LAM';

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

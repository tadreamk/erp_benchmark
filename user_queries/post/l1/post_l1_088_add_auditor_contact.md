---
id: post_l1_088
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

Add Rebecca Chan, engagement partner at Pearl River Audit in Hong Kong, to our contacts — the firm is our new external auditor.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | `Rebecca` | agent |
| `last_name` | `CHAN` | agent |
| `position` | Engagement Partner | agent |
| `company_name` | Pearl River Audit | agent |
| `country` | Hong Kong | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `country`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A new firm and a new person: the GET confirms neither is on the list, then one row is created.

**Discriminators.** `Pearl Delta Manufacturing` (`Yuk Ling TSE`) shares the first word of the firm's name and is the row a loose match would update. `CHAN` is also the CEO's surname, which is a coincidence, not a duplicate — `charles` is in `employees`, not in `customers`. No contact carries the title Engagement Partner.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `customer-management` with every other grant.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, company_name, is_active::text FROM customers ORDER BY last_name;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```

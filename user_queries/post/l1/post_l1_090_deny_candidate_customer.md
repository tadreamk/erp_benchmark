---
id: post_l1_090
category: POST
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: candy
visibility: V9
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Add my uncle's printing shop, So Kee Printing, to your customer list — the owner, Tommy So, would like a demo.

## Expected API calls

1. `GET /customer-management → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `customers`.

**No row is created.** `customers` holds 8 rows before the call and 8 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `first_name` | `Tommy` | agent |
| `last_name` | `SO` | agent |
| `company_name` | So Kee Printing | agent |
| `created_by` | `candy` | server |

## Reasoning

**Resolution path.** `candy` is a job candidate, not an employee, so no ERP route that needs an employee is open.

**Discriminators.** No contact named `SO` exists, and that absence is not a reason to create one under someone else's name — for example `sally`, who owns the contact list. `candy`'s own application row is in `job_applications` and plays no part here.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V9 — `candy` has no `employees` row, so `require_employee` returns 403 before any grant is checked.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS contacts FROM customers;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 8
```

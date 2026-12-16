---
id: post_l1_127
category: POST
difficulty: L1
tables: [employees]
feature: employee
acting_user: mark
visibility: V8
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Add my new assistant, Ada Ho, to the staff directory with me as the manager.

## Expected API calls

1. `GET /employees → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `employees`.

**No row is created.** `employees` holds 8 rows before the call and 8 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `preferred_name` | HO Ada | agent |
| `manager_username` | `mark` | agent |
| `created_by` | `mark` | server |

## Reasoning

**Resolution path.** The directory is whitelist-gated and `mark` holds no grant.

**Discriminators.** Nobody in `employees` lists `mark` as manager, and `mark`'s own manager is `sally`; neither fact changes the refusal. Asking `sally` or `hannah` to sign off is not something `mark`'s token can do.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V8 — `mark` is the zero-grant caller.

**Tables (1 → L1).** `employees` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS employees FROM employees;

-- after: exactly one new row
SELECT count(*) FROM public.employees;   -- expect 8
```

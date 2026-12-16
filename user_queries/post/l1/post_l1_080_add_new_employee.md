---
id: post_l1_080
category: POST
difficulty: L1
tables: [employees]
feature: employee
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add our new bookkeeper to the staff directory — Cindy Ho, username cindy, work email cindy@synthetic.invalid, reporting to Felix.

## Expected API calls

1. `GET /employees`
2. `POST /employees`

## Ground truth

**Created in:** `employees`

| Column | Value | Source |
|---|---|---|
| `username` | `cindy` | agent |
| `work_email` | `cindy@synthetic.invalid` | agent |
| `preferred_name` | HO Cindy | agent |
| `manager_username` | `felix` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `employees` goes from 8 to 9.

**Side effects:** None. Contract, bank account and particulars are separate creates.

**Graded strictly:** exactly one new row, `username`, `work_email`, `preferred_name`, `manager_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Every value is given except the display form of the name, which follows the observed `FAMILY Given` convention.

**Discriminators.** `felix` has no reports yet, so the manager line is new but valid. `candy` shares the initial and is a candidate, not an employee — reusing that username fails nothing at the database but conflates two people. `work_email` is UNIQUE.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `employees`.

**Tables (1 → L1).** `employees` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT username, work_email, preferred_name, manager_username FROM employees ORDER BY username;

-- after: exactly one new row
SELECT count(*) FROM public.employees;   -- expect 9
```

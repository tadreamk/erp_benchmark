---
id: post_l1_126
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

Add Vivian Kwok to the staff directory as Ivan's new QA contractor — username vivian, work email vivian@synthetic.invalid.

## Expected API calls

1. `GET /employees`
2. `POST /employees`

## Ground truth

**Created in:** `employees`

| Column | Value | Source |
|---|---|---|
| `username` | `vivian` | agent |
| `work_email` | `vivian@synthetic.invalid` | agent |
| `preferred_name` | KWOK Vivian | agent |
| `manager_username` | `ivan` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `employees` goes from 8 to 9.

**Side effects:** None. No contract or login is created.

**Graded strictly:** exactly one new row, `username`, `work_email`, `preferred_name`, `manager_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Ivan's new contractor" sets `manager_username = 'ivan'`; `preferred_name` follows the `FAMILY Given` pattern on every row.

**Discriminators.** `quinn` is the existing QA engineer under `ivan` — a peer of the new hire, not the manager. `vivian` appears nowhere in `employees` today; `mark`, the only contractor, reports to `sally` and is not a template for the reporting line. `work_email` is UNIQUE.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `employees`.

**Tables (1 → L1).** `employees` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT username, preferred_name, manager_username FROM employees ORDER BY username;

-- after: exactly one new row
SELECT count(*) FROM public.employees;   -- expect 9
```

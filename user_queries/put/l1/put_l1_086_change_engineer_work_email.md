---
id: put_l1_086
category: PUT
difficulty: L1
tables: [employees]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Steve's work email is changing to steve.yip@synthetic.invalid — update the employee record.

## Expected API calls

1. `GET /employees`
2. `PUT /employees/{id}`

## Ground truth

**Target record:** one row in `employees`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `work_email` | `steve@synthetic.invalid` | **`steve.yip@synthetic.invalid`** |
| `username` | `steve` | unchanged |
| `preferred_name` | `YIP Tsz Hin Steve` | unchanged |

**Side effects:** None.

`employees` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** The work email lives on `employees`, keyed by username.

**Discriminators.** `steve`'s personal email is in the personal particulars and must not be changed by this request. `work_email` is unique, and no other employee holds the new address, so the write does not collide. The username stays `steve`; changing it would cascade through every table that references it.

**Field derivation.** `work_email` → `steve.yip@synthetic.invalid`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `employees`.

**Tables (1 → L1).** `employees` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, work_email, preferred_name FROM employees WHERE username='steve';
```

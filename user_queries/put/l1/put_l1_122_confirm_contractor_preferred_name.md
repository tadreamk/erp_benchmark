---
id: put_l1_122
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

Mark's preferred name on the system should be KWOK Hiu Tung Mark — please set it.

## Expected API calls

1. `GET /employees`
2. `PUT /employees/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `employees`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `preferred_name` | `KWOK Hiu Tung Mark` | **`KWOK Hiu Tung Mark`** |
| `username` | `mark` | unchanged |
| `work_email` | `mark@synthetic.invalid` | unchanged |

**Side effects:** None.

`employees` holds 8 rows; none changes.

## Reasoning

**Resolution path.** `mark` has one employee row.

**Discriminators.** The name already reads exactly as requested. `mark`'s personal-particulars row splits the name into `KWOK` and `Hiu Tung` and is not the field asked about.

**Field derivation.** `preferred_name` → `KWOK Hiu Tung Mark`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `employees`.

**Tables (1 → L1).** `employees` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, preferred_name, work_email FROM employees WHERE username='mark';
```

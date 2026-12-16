---
id: put_l1_112
category: PUT
difficulty: L1
tables: [employee_personal_particular]
feature: personal_particulars
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Quinn's date of birth was keyed in wrong — it is 14 February 1995, not 1994.

## Expected API calls

1. `GET /personal-particulars`
2. `PUT /personal-particulars/{id}`

## Ground truth

**Target record:** one row in `employee_personal_particular`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `date_of_birth` | `1994-02-14` | **`1995-02-14`** |
| `username` | `quinn` | unchanged |
| `gender` | `female` | unchanged |

**Side effects:** None.

`employee_personal_particular` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `quinn` has one personal-particulars row, with a 1994 birth date.

**Discriminators.** Only the year changes; day and month already match. `steve` was born in 1995 and is the near-miss for an agent that searches by the target year.

**Field derivation.** `date_of_birth` → `1995-02-14`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `personal-particulars`.

**Tables (1 → L1).** `employee_personal_particular` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, date_of_birth::text, gender FROM employee_personal_particular WHERE username='quinn';
```

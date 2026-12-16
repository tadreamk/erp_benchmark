---
id: put_l2_070
category: PUT
difficulty: L2
tables: [contracts, employees]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The contract that runs out at the end of this year — extend it to 31 March 2027.

## Expected API calls

1. `GET /contracts`
2. `GET /employees`
3. `PUT /contracts/{id}`

## Ground truth

**Target record:** one row in `contracts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `employment_end_date` | `2026-12-31` | **`2027-03-31`** |
| `username` | `mark` | unchanged |
| `position` | `Sales & Marketing Executive (Contract)` | unchanged |
| `is_active` | `true` | unchanged |
| `preferred_name` | `KWOK Hiu Tung Mark` | unchanged |

**Side effects:** None.

`contracts` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** One active contract ends on 31 December 2026 — `mark`'s.

**Discriminators.** `hannah`'s and `quinn`'s old contracts also have end dates, but they ended in 2020 and 2025 and are inactive. The open-ended contracts have no end date to extend. Pay and leave terms stay as they are.

**Field derivation.** `employment_end_date` → `2027-03-31`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `contracts`.

**Tables (2 → L2).** `contracts` holds the end date; `employees` names the person in the response.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT c.username, c.position, c.employment_end_date::text, c.is_active::text, e.preferred_name FROM contracts c JOIN employees e ON e.username=c.username WHERE c.is_active AND c.employment_end_date='2026-12-31';
```

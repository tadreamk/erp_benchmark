---
id: put_l2_065
category: PUT
difficulty: L2
tables: [employee_personal_particular, contracts]
feature: personal_particulars
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Our part-time engineer has a new mobile number, +852 5100 0020 — update their details.

## Expected API calls

1. `GET /contracts`
2. `GET /personal-particulars`
3. `PUT /personal-particulars/{id}`

## Ground truth

**Target record:** one row in `employee_personal_particular`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `mobile_phone` | `+852 5100 0010` | **`+852 5100 0020`** |
| `username` | `quinn` | unchanged |
| `employment_type` | `Part-time` | unchanged |

**Side effects:** None.

`employee_personal_particular` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** One active contract is `Part-time` — `quinn`'s.

**Discriminators.** `quinn`'s old intern contract is inactive, so it does not make a second match. `mark` is the other non-full-time employee, but `mark` is a `Contractor`. The personal email must not change.

**Field derivation.** `mobile_phone` → `+852 5100 0020`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `contracts` and `personal-particulars`.

**Tables (2 → L2).** `contracts` resolves the employment type to a person; `employee_personal_particular` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT pp.username, pp.mobile_phone, c.employment_type FROM employee_personal_particular pp JOIN contracts c ON c.username=pp.username AND c.is_active WHERE c.employment_type='Part-time';
```

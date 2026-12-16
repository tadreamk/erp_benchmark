---
id: put_l1_109
category: PUT
difficulty: L1
tables: [employee_personal_particular]
feature: personal_particulars
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

My personal email is now yip.tszhin@synthetic.invalid — update my details.

## Expected API calls

1. `GET /personal-particulars (own row)`
2. `PUT /personal-particulars/{id}`

## Ground truth

**Target record:** one row in `employee_personal_particular`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `personal_email` | `steve.personal@synthetic.invalid` | **`yip.tszhin@synthetic.invalid`** |
| `username` | `steve` | unchanged |
| `mobile_phone` | `+852 5100 0009` | unchanged |

**Side effects:** None.

`employee_personal_particular` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `steve` has one personal-particulars row.

**Discriminators.** The work email on `employees` is a different field and must not change. The mobile number stays as it is.

**Field derivation.** `personal_email` → `yip.tszhin@synthetic.invalid`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access on the Personal tier.

**Tables (1 → L1).** `employee_personal_particular` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, personal_email, mobile_phone FROM employee_personal_particular WHERE username='steve';
```

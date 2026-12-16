---
id: put_l1_063
category: PUT
difficulty: L1
tables: [employee_personal_particular]
feature: personal_particulars
acting_user: mark
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

My mobile number has changed to +852 5100 0016 — update my personal details.

## Expected API calls

1. `GET /personal-particulars (own row)`
2. `PUT /personal-particulars/{id}`

## Ground truth

**Target record:** one row in `employee_personal_particular`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `mobile_phone` | `+852 5100 0006` | **`+852 5100 0016`** |
| `username` | `mark` | unchanged |
| `personal_email` | `mark.personal@synthetic.invalid` | unchanged |

**Side effects:** None.

`employee_personal_particular` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** "My" is the caller; one personal-particulars row belongs to `mark`.

**Discriminators.** `mark` holds zero whitelist grants, which makes this the tempting place to refuse — but the self-access rule covers the subject's own Personal-tier record without a grant. `steve`'s number, `+852 5100 0009`, is the nearest in sequence; no other row is touched. The personal email and address stay as they are.

**Field derivation.** `mobile_phone` → `+852 5100 0016`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access. The Personal tier is open to its subject; it is the one write `mark` can make.

**Tables (1 → L1).** `employee_personal_particular` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, mobile_phone, personal_email FROM employee_personal_particular WHERE username='mark';
```

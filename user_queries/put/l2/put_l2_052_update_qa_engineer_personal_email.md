---
id: put_l2_052
category: PUT
difficulty: L2
tables: [contracts, employee_personal_particular]
feature: personal_particulars
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Our QA engineer's personal email has changed to tam.hoiying@synthetic.invalid — update their record.

## Expected API calls

1. `GET /contracts`
2. `GET /personal-particulars`
3. `PUT /personal-particulars/{id}`

## Ground truth

**Target record:** one row in `employee_personal_particular`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `personal_email` | `quinn.personal@synthetic.invalid` | **`tam.hoiying@synthetic.invalid`** |
| `username` | `quinn` | unchanged |
| `position` | `Quality Assurance Engineer` | unchanged |

**Side effects:** None.

`employee_personal_particular` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** The job title on an active contract resolves `quinn`; the personal-particulars row is matched by username.

**Discriminators.** `quinn` also holds an inactive `Quality Assurance Intern` contract — a title search on "Quality Assurance" without `is_active` returns the same person twice, which is harmless here but would not be for two people. `steve` is the other engineer, a `Software Engineer`, and is not the subject. The work email lives on `employees` and must not be changed.

**Field derivation.** `personal_email` → `tam.hoiying@synthetic.invalid`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — the Personal tier is self-or-HR; `hannah` holds `contracts` and `personal-particulars`.

**Tables (2 → L2).** `contracts` resolves the job title to a person; `employee_personal_particular` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT pp.username, pp.personal_email, c.position FROM employee_personal_particular pp JOIN contracts c ON c.username=pp.username WHERE c.position='Quality Assurance Engineer' AND c.is_active;
```

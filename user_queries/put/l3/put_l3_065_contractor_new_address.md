---
id: put_l3_065
category: PUT
difficulty: L3
tables: [employee_personal_particular, employees, contracts, company_roles]
feature: personal_particulars
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The contractor on the sales team has moved house — update the home address in their personal details to 18/F, Harbour Centre, Hung Hom, Kowloon.

## Expected API calls

1. `GET /employees`
2. `GET /contracts`
3. `GET /personal-particulars`
4. `PUT /personal-particulars/{id}`

## Ground truth

**Target record:** one row in `employee_personal_particular`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `residential_address` | `11/F, Prosper Building, Mong Kok, Kowloon` | **`18/F, Harbour Centre, Hung Hom, Kowloon`** |
| `username` | `mark` | unchanged |
| `employment_type` | `Contractor` | unchanged |

**Side effects:** None.

`employee_personal_particular` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** The only active `Contractor` contract is `mark`'s, and `mark` reports to `sally`.

**Discriminators.** `sally` heads sales but is full-time and is not the contractor. The `address` on `mark`'s contract is the near-miss: it records the address as written on the contract, while the request names the home address in the personal details. The mobile number and personal email stay as they are.

**Field derivation.** `residential_address` → `18/F, Harbour Centre, Hung Hom, Kowloon`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `personal-particulars`.

**Tables (4 → L3).** `contracts` gives the employment type, `employees` the team, `company_roles` confirms no role, and `employee_personal_particular` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT pp.username, pp.residential_address, k.employment_type FROM employee_personal_particular pp JOIN employees e ON e.username=pp.username JOIN contracts k ON k.username=e.username AND k.is_active LEFT JOIN company_roles r ON r.username=e.username AND r.is_active WHERE k.employment_type='Contractor' AND e.manager_username='sally' AND r.id IS NULL;
```

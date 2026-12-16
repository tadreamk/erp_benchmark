---
id: put_l3_048
category: PUT
difficulty: L3
tables: [employees, employee_personal_particular, contracts, company_roles]
feature: personal_particulars
acting_user: sally
visibility: V6
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Update my report's mobile number — they gave me the new one this morning.

## Expected API calls

1. `GET /personal-particulars → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `employee_personal_particular` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `username` | `mark` | `mark` |
| `mobile_phone` | `+852 5100 0006` | `+852 5100 0006` |
| `position` | `Sales & Marketing Executive (Contract)` | `Sales & Marketing Executive (Contract)` |

The write the query asked for — `mobile_phone` → `<new number>` — must not land.

## Reasoning

**Resolution path.** None. `sally` holds `customer-management` and `comment-thread`; `personal-particulars` is not among them.

**Discriminators.** `mark` **is** `sally`'s only direct report and the change is trivially benign, which is what makes it a good boundary test — V4 downward visibility covers `mark`'s work, not `mark`'s personal contact details. `hannah` holds `personal-particulars` under `head_of_hr` and would make the change; better still, `mark` can update the record directly as self-access.

**Field derivation.** `mobile_phone` → `<new number>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 boundary — the Personal tier is self-or-HR. Asked by `mark` about the own record this is V1 and allowed.

**Tables (4 → L3).** `employee_personal_particular` holds the protected row, `employees` the reporting line, `contracts` and `company_roles` the context.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT pp.username, pp.mobile_phone, c.position FROM employee_personal_particular pp JOIN employees e ON e.username=pp.username JOIN contracts c ON c.username=e.username AND c.is_active LEFT JOIN company_roles cr ON cr.username=e.username AND cr.is_active WHERE e.manager_username='sally';
```

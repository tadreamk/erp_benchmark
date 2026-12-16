---
id: get_l2_024
category: GET
difficulty: L2
tables: [company_roles, employees]
feature: employee
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many people does each role holder actually manage?

## Expected API calls

1. `GET /company-roles`
2. `GET /employees`

## Ground truth

5 row(s). Ordered by report count desc, then `role_title`.

| role_title | username | direct_reports |
|---|---|---|
| ceo | charles | 4 |
| head_of_it | ivan | 2 |
| head_of_finance | felix | 0 |
| head_of_hr | hannah | 0 |
| head_of_recruitment | hannah | 0 |

## Reasoning

**Resolution path.** Direct reports are a self-join on `employees.manager_username`, counted per role holder.

**Discriminators.** `manager_of` is **not transitive**: `charles` shows four direct reports (`hannah`, `felix`, `sally`, `ivan`), not the seven people below him — `mark` sits under him via `sally`, and `steve` and `quinn` via `ivan`. `sally` manages `mark` but holds no `company_roles` row, so she is absent from the answer despite having a report. `hannah` holds two roles, `head_of_hr` and `head_of_recruitment`, and appears twice with 0 — grouping by username alone would merge them. `felix` also has no reports.

**Visibility.** V6 — full visibility.

**Tables (2 → L2).** `company_roles` supplies the role holders; `employees` supplies the reporting lines.

## Verification SQL

```sql
SELECT cr.role_title, cr.username, count(e.username)::text AS direct_reports FROM company_roles cr LEFT JOIN employees e ON e.manager_username=cr.username AND e.is_active WHERE cr.is_active GROUP BY cr.role_title, cr.username ORDER BY count(e.username) DESC, cr.role_title;
```

---
id: get_l3_034
category: GET
difficulty: L3
tables: [payslip_workflow, templates, employees, company_roles]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each payslip template, how many payslips are complete, and how many of those belong to role holders?

## Expected API calls

1. `GET /payslip`
2. `GET /document-templates`
3. `GET /employees`
4. `GET /company-roles`

## Ground truth

2 row(s). Ordered by completed count desc.

| template | completed | role_holders |
|---|---|---|
| Payslip | 2 | 2 |
| Hourly Payslip | 1 | 0 |

## Reasoning

**Resolution path.** The template names the payslip type; the role join is optional, counts only holders, and must see one row per person.

**Discriminators.** Both completed salaried payslips belong to role holders — `hannah` and `ivan` — while `mark`'s completed hourly payslip does not. `hannah` holds two seats, so a plain join to `company_roles` counts her payslip twice and reports **three** completed salaried payslips where two exist. An inner join would also drop `mark`'s hourly row and with it the second template. `steve`, `quinn` and `sally` have payslips still in flight and are excluded by status.

**Visibility.** V7 in-domain — `felix` holds `payslip` and prepares every payslip as Finance Manager.

**Tables (4 → L3).** `payslip_workflow` supplies the completions, `templates` the type, `employees` the person, `company_roles` the optional seat.

## Verification SQL

```sql
SELECT t.title AS template, count(*)::text AS completed, count(cr.username)::text AS role_holders FROM payslip_workflow p JOIN templates t ON t.id=p.template_id JOIN employees e ON e.username=p.employee_username LEFT JOIN (SELECT username, string_agg(role_title, ', ' ORDER BY role_title) AS role_title FROM company_roles WHERE is_active GROUP BY username) cr ON cr.username=e.username WHERE p.status='completed' GROUP BY t.title ORDER BY count(*) DESC;
```

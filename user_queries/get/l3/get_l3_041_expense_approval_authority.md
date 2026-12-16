---
id: get_l3_041
category: GET
difficulty: L3
tables: [expenses, employees, company_roles, expense_categories]
feature: expense_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who has been approving expenses, what authority do they hold, and in which categories?

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /employees`
3. `GET /company-roles`
4. `GET /expense-management/categories`

## Ground truth

2 row(s). Ordered by approval count desc, then approver.

| approver | role | category |
|---|---|---|
| CHAN Kar Lok Charles | ceo | Software & Licences |
| CHAN Kar Lok Charles | ceo | Training & Conference |

## Reasoning

**Resolution path.** `approved_by` is populated only on settled expenses; the role join establishes what authority the approver actually held.

**Discriminators.** Both approvals are `charles`'s, so the answer is narrow — the interesting part is what is absent. `felix` holds `head_of_finance` and has approved **nothing**; his own `Annual analytics platform licence` is waiting at `ceo_approval`. An agent that reports the Head of Finance as an approver because he is the obvious candidate has substituted expectation for data. The other three unfinished expenses have no approver either.

**Visibility.** V6 — `charles` holds `expense-management` and `company-roles`.

**Tables (4 → L3).** `expenses` supplies the approvals, `employees` the approver, `company_roles` their authority, `expense_categories` the category split.

## Verification SQL

```sql
SELECT e.preferred_name AS approver, coalesce(cr.role_title,'—') AS role, c.title AS category FROM expenses x JOIN employees e ON e.username=x.approved_by JOIN expense_categories c ON c.id=x.expense_category_id LEFT JOIN (SELECT username, string_agg(role_title, ', ' ORDER BY role_title) AS role_title FROM company_roles WHERE is_active GROUP BY username) cr ON cr.username=e.username WHERE x.status='finished' GROUP BY e.preferred_name, cr.role_title, c.title ORDER BY count(*) DESC, e.preferred_name;
```

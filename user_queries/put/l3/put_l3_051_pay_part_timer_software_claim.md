---
id: put_l3_051
category: PUT
difficulty: L3
tables: [reimbursement_requests, employees, contracts, expense_categories]
feature: reimbursement
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The approved software claim from the part-timer in Ivan's team — pay it out.

## Expected API calls

1. `GET /employees`
2. `GET /contracts`
3. `GET /reimbursement`
4. `PUT /reimbursement/{id}`

## Ground truth

**Target record:** one row in `reimbursement_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `approved` | **`paid`** |
| `ceo_username` | `_(not selected)_` | **`<not graded: may be set to charles>`** |
| `linked_expense_id` | `_(not selected)_` | **`<not graded: may be linked to a new expense for the claim>`** |
| `funding_allocation` | `_(not selected)_` | **`<not graded: may be set when the expense is created>`** |
| `employee_username` | `quinn` | unchanged |
| `title` | `Test-management software add-on` | unchanged |
| `total_value` | `4200.00` | unchanged |
| `category` | `Software & Licences` | unchanged |

**Side effects:** None required. The schema says a claim sent to the CEO creates an expense; creating that `expenses` row and linking it on the way to `paid` is also acceptable and is not graded.

`reimbursement_requests` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `ivan`'s team is `steve` and `quinn`; the active part-time contract is `quinn`'s; `quinn`'s software claim is the test-management add-on, `approved`.

**Discriminators.** `steve` also has a `Software & Licences` claim, the personal monitor, but it is `rejected` and `steve` is full-time. `quinn`'s other claim, the testing course, is `Training & Conference` and only `pre_approved`. `ivan`'s own server part is software too, but `ivan` is not in `ivan`'s team.

**Field derivation.** `status` → `paid`, `ceo_username` → `<not graded: may be set to charles>`, `linked_expense_id` → `<not graded: may be linked to a new expense for the claim>`, `funding_allocation` → `<not graded: may be set when the expense is created>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V5 — skip-level: `quinn` reports to `ivan`, who reports to `charles`. The access comes from `charles`'s `reimbursement` grant, not from the chain.

**Tables (4 → L3).** `employees` defines the team, `contracts` the employment type, `expense_categories` the category, and `reimbursement_requests` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.title, r.status, r.total_value::text, c.title AS category FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username JOIN contracts k ON k.username=e.username AND k.is_active JOIN expense_categories c ON c.id=r.expense_category_id WHERE e.manager_username='ivan' AND k.employment_type='Part-time' AND c.title='Software & Licences' AND r.status='approved';
```

---
id: post_l3_013
category: POST
difficulty: L3
tables: [reimbursement_requests, expenses, expense_categories, employees]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Turn the paid seminar claim into a company expense so it shows in the category totals.

## Expected API calls

1. `GET /reimbursement`
2. `GET /expense-management/expenses`
3. `GET /expense-management/categories`
4. `POST /expense-management/expenses`

## Ground truth

**Created in:** `expenses`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming the employment law seminar | agent |
| `total_value` | `2600.00` | agent |
| `expense_category_id` | the Training & Conference id | agent |
| `funding_allocation` | `[]` | default |
| `status` | `pending` | default |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `expenses` goes from 6 to 7.

**Side effects:** The claim's `linked_expense_id` in `reimbursement_requests` is updated to the new expense.

**Graded strictly:** exactly one new row, `title`, `total_value`, `expense_category_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The `paid` claim is `hannah`'s employment law seminar fee; its amount and category carry across to the expense.

**Discriminators.** Creating the expense is only half the operation — `reimbursement_requests.linked_expense_id` must then be set, or the two records drift apart with no way to tell they are the same money. `mark`'s `confirmed` collateral claim shows the finished shape: linked to the recruitment fair expense, with a funding allocation. `quinn`'s `approved` software add-on is not yet paid and is not the target. Leaving the link null risks the seminar being expensed twice.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `reimbursement` and `expense-management`.

**Tables (4 → L3).** `reimbursement_requests` supplies the claim, `expenses` is the write target, `expense_categories` the category, `employees` the claimant.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.id::text, r.employee_username, r.title, r.status::text, r.total_value::text, r.linked_expense_id::text FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username WHERE r.status='paid';

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 7
```

---
id: post_l3_058
category: POST
difficulty: L3
tables: [reimbursement_requests, employees, expense_categories, company_roles]
feature: reimbursement
acting_user: felix
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Claim back the 2,300 I paid for my CPA renewal course, and route it to the CEO for approval.

## Expected API calls

1. `GET /employees`
2. `GET /company-roles`
3. `GET /expense-management/categories`
4. `POST /reimbursement`

## Ground truth

**Created in:** `reimbursement_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `felix` | server |
| `manager_username` | `charles` | agent |
| `title` | free text naming the CPA renewal course | agent |
| `reason` | free text | agent |
| `estimated_amount` | `2300.00` | agent |
| `expense_category_id` | optional; may be null | agent |
| `status` | `pending_pre_approval` | default |
| `file_urls` | `[]` | default |

**Row count:** `reimbursement_requests` goes from 8 to 9.

**Side effects:** None until `charles` acts.

**Graded strictly:** exactly one new row, `manager_username`, `title`, `reason`, `estimated_amount`, `expense_category_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The manager comes from `employees`, the CEO from `company_roles` (they are the same person here), the category from `expense_categories`.

**Discriminators.** `felix` has no claims yet. `Training & Conference` covers course fees; `Software & Licences` does not. `hannah`'s paid seminar fee is the precedent with `charles` as the pre-approving manager; `approver_username` stays empty until finance reviews the receipts.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access.

**Tables (4 → L3).** `employees` gives the manager, `company_roles` the CEO, `expense_categories` the category, `reimbursement_requests` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.manager_username, r.role_title, (SELECT title FROM expense_categories WHERE title='Training & Conference') AS category FROM employees e LEFT JOIN company_roles r ON r.username=e.manager_username AND r.is_active WHERE e.username='felix';

-- after: exactly one new row
SELECT count(*) FROM public.reimbursement_requests;   -- expect 9
```

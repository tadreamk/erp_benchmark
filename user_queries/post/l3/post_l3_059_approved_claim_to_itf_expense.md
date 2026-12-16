---
id: post_l3_059
category: POST
difficulty: L3
tables: [expenses, reimbursement_requests, expense_categories, funding_sources]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

File the QA engineer's approved software add-on claim as a company expense under its own category, funded by the ITF grant.

## Expected API calls

1. `GET /reimbursement`
2. `GET /expense-management/categories`
3. `GET /funding-sources`
4. `POST /expense-management/expenses`

## Ground truth

**Created in:** `expenses`

| Column | Value | Source |
|---|---|---|
| `title` | free text naming the test-management software add-on | agent |
| `total_value` | `4200.00` | agent |
| `expense_category_id` | the Software & Licences category id | agent |
| `funding_allocation` | one element of 4200.00 against the Innovation and Technology Fund source id | agent |
| `status` | `pending` | default |
| `is_active` | `true` | default |
| `created_by` | `felix` | server |

**Row count:** `expenses` goes from 6 to 7.

**Side effects:** None until approval. The claim itself is not changed.

**Graded strictly:** exactly one new row, `title`, `total_value`, `expense_category_id`, `funding_allocation`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `quinn` has two claims; the approved one is the software add-on, and its category is carried over.

**Discriminators.** `quinn`'s `Automated testing course` is only `pre_approved` and is not the one asked for. `Server hardware refresh` is the other ITF-funded expense and a different purchase. `Internal R&D Allocation` is pending and could not fund anything.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `reimbursement`, `expense-management` and `funding-sources`.

**Tables (4 → L3).** `reimbursement_requests` gives the claim, `expense_categories` its category, `funding_sources` the ITF id, `expenses` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.employee_username, r.title, r.status::text, r.total_value::text, c.title AS category FROM reimbursement_requests r JOIN expense_categories c ON c.id=r.expense_category_id WHERE r.employee_username='quinn' ORDER BY r.title;

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 7
```

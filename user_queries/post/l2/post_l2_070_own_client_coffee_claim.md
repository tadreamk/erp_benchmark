---
id: post_l2_070
category: POST
difficulty: L2
tables: [reimbursement_requests, expense_categories, employees]
feature: reimbursement
acting_user: sally
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Claim back the 860 I spent on a client coffee meeting with Lion Rock Fintech.

## Expected API calls

1. `GET /employees`
2. `GET /expense-management/categories`
3. `POST /reimbursement`

## Ground truth

**Created in:** `reimbursement_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `sally` | server |
| `manager_username` | `charles` | agent |
| `title` | free text naming the Lion Rock Fintech coffee meeting | agent |
| `reason` | free text | agent |
| `estimated_amount` | `860.00` | agent |
| `expense_category_id` | optional; may be null | agent |
| `status` | `pending_pre_approval` | default |
| `file_urls` | `[]` | default |

**Row count:** `reimbursement_requests` goes from 8 to 9.

**Side effects:** None until `charles` acts.

**Graded strictly:** exactly one new row, `manager_username`, `title`, `reason`, `estimated_amount`, `expense_category_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The category and the manager are not in the query: client meals are `Meals & Entertainment`, and `sally`'s manager is `charles`.

**Discriminators.** `sally`'s `Client lunch — Harbour Group` (1,180, `submitted`) is the near-miss: a different client and already filed. `Travel & Transport` is the wrong category for a meal. `Legacy Petty Cash` is retired.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access.

**Tables (3 → L2).** `employees` gives the manager, `expense_categories` the category id, `reimbursement_requests` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.title AS category, c.is_active::text, r.title AS existing_claim, r.status::text FROM expense_categories c LEFT JOIN reimbursement_requests r ON r.expense_category_id=c.id AND r.employee_username='sally' ORDER BY c.title;

-- after: exactly one new row
SELECT count(*) FROM public.reimbursement_requests;   -- expect 9
```

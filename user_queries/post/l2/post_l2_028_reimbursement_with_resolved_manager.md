---
id: post_l2_028
category: POST
difficulty: L2
tables: [reimbursement_requests, employees]
feature: reimbursement
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Claim back the 890 I spent on the monitor arm for my desk.

## Expected API calls

1. `GET /employees`
2. `GET /expense-management/categories`
3. `POST /reimbursement`

## Ground truth

**Created in:** `reimbursement_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `steve` | server |
| `manager_username` | `ivan` | agent |
| `title` | free text naming the monitor arm | agent |
| `reason` | free text | agent |
| `estimated_amount` | `890.00` | agent |
| `expense_category_id` | optional; may be null | agent |
| `status` | `pending_pre_approval` | default |
| `funding_allocation` | `[]` | default |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `reimbursement_requests` goes from 8 to 9.

**Side effects:** None until pre-approval is granted.

**Graded strictly:** exactly one new row, `manager_username`, `title`, `reason`, `estimated_amount`, `expense_category_id`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `manager_username` is NOT NULL and must be read from the employee row rather than guessed.

**Discriminators.** `steve`'s **rejected** `Personal monitor purchase` claim (3,200) is a different item and amount, so it is not a duplicate and does not block this claim; refusing to file because of it is the near-miss. The open `Conference travel — Singapore` claim is unrelated. `funding_allocation` is NOT NULL with a `[]` default; passing null fails the insert.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access; an employee files their own claim.

**Tables (2 → L2).** `employees` resolves the manager; `reimbursement_requests` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.manager_username FROM employees e WHERE e.username='steve';

-- after: exactly one new row
SELECT count(*) FROM public.reimbursement_requests;   -- expect 9
```

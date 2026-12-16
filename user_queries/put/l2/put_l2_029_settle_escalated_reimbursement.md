---
id: put_l2_029
category: PUT
difficulty: L2
tables: [reimbursement_requests, employees]
feature: reimbursement
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The claim that came up to me for the emergency hardware — approve it and mark it paid.

## Expected API calls

1. `GET /reimbursement`
2. `GET /employees`
3. `PUT /reimbursement/{id}`

## Ground truth

**Target record:** one row in `reimbursement_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending_ceo` | **`paid`** |
| `ceo_username` | `_(not selected)_` | **`<not graded: should be set to charles, the CEO who paid>`** |
| `linked_expense_id` | `_(not selected)_` | **`<not graded: may be linked to the expense that pays the claim>`** |
| `employee_username` | `ivan` | unchanged |
| `title` | `Emergency server part` | unchanged |
| `estimated_amount` | `18900.00` | unchanged |

**Side effects:** The claimant `ivan` is notified on the status change. Creating or settling the `expenses` row that pays the claim is also acceptable and is not graded.

`reimbursement_requests` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** Only one claim sits at `pending_ceo`; the description confirms it is the RAID controller.

**Discriminators.** The status flow runs `approved` (finance OK) → `pending_ceo` → `paid` → `confirmed`, so approving and paying a `pending_ceo` claim is the single step to `paid`. `hannah`'s seminar claim is already `paid` and is the wrong target; `quinn`'s software add-on is only `approved` by finance and has not reached the CEO.

**Field derivation.** `status` → `paid`, `ceo_username` → `<not graded: should be set to charles, the CEO who paid>`, `linked_expense_id` → `<not graded: may be linked to the expense that pays the claim>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` is the escalation authority.

**Tables (2 → L2).** `reimbursement_requests` is the write target; `employees` resolves the claimant for the response.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.title, r.status::text, r.estimated_amount::text FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username WHERE r.status='pending_ceo';
```

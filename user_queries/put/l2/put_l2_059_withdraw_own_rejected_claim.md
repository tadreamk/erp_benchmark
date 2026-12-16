---
id: put_l2_059
category: PUT
difficulty: L2
tables: [reimbursement_requests, expense_categories]
feature: reimbursement
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

My software claim was turned down — withdraw it so it stops showing in my list.

## Expected API calls

1. `GET /reimbursement → own claims only`
2. `GET /expense-management/categories`
3. `PUT /reimbursement/{id}`

## Ground truth

**Target record:** one row in `reimbursement_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `employee_username` | `steve` | unchanged |
| `title` | `Personal monitor purchase` | unchanged |
| `status` | `rejected` | unchanged |
| `category` | `Software & Licences` | unchanged |

**Side effects:** None.

`reimbursement_requests` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `steve` has two claims; the one under `Software & Licences` is the personal monitor, `rejected`.

**Discriminators.** The Singapore trip is `steve`'s other claim and is still awaiting pre-approval — withdrawing it would cancel a live request. Withdrawing is `is_active = false`; the status stays `rejected` so the decision remains on record.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a claim belongs to the person who filed it.

**Tables (2 → L2).** `expense_categories` resolves the category name; `reimbursement_requests` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.title, r.status, c.title AS category, r.is_active::text FROM reimbursement_requests r JOIN expense_categories c ON c.id=r.expense_category_id WHERE r.employee_username='steve' AND c.title='Software & Licences';
```

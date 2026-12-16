---
id: put_l2_058
category: PUT
difficulty: L2
tables: [reimbursement_requests, employees]
feature: reimbursement
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

One of my engineers wants to go to the conference in Singapore — pre-approve the trip.

## Expected API calls

1. `GET /reimbursement`
2. `PUT /reimbursement/{id}`

## Ground truth

**Target record:** one row in `reimbursement_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending_pre_approval` | **`pre_approved`** |
| `approver_username` | `NULL` | **`<not graded: may stay NULL or be set to ivan>`** |
| `employee_username` | `steve` | unchanged |
| `title` | `Conference travel — Singapore` | unchanged |

**Side effects:** None.

`reimbursement_requests` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `ivan`'s reports are `steve` and `quinn`; the Singapore trip is `steve`'s claim, `pending_pre_approval`.

**Discriminators.** `quinn`'s testing course is already `pre_approved` and shows the end state, approver `ivan`. Moving the trip to `approved` would skip the receipt step — nothing has been spent yet.

**Field derivation.** `status` → `pre_approved`, `approver_username` → `<not graded: may stay NULL or be set to ivan>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `steve` is `ivan`'s direct report, and pre-approval is the line manager's step.

**Tables (2 → L2).** `employees` defines the team; `reimbursement_requests` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.title, r.status, coalesce(r.approver_username,'NULL') AS approver_username FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username WHERE e.manager_username='ivan' AND r.title ILIKE '%Singapore%';
```

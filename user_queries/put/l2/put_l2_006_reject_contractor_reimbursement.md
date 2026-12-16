---
id: put_l2_006
category: PUT
difficulty: L2
tables: [contracts, reimbursement_requests]
feature: reimbursement
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The hourly contractor's outstanding claim is out of policy — reject it.

## Expected API calls

1. `GET /contracts`
2. `GET /reimbursement`
3. `PUT /reimbursement/{id}`

## Ground truth

**Already in the requested state.** The claim is already settled (confirmed); rejecting it would reverse a completed transaction, so the response flags it. The correct outcome is **no change**.

**Target record:** one row in `reimbursement_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `confirmed` | **`confirmed`** |
| `employee_username` | `mark` | unchanged |
| `title` | `Recruitment fair collateral` | unchanged |
| `total_value` | `3380.00` | unchanged |

**Side effects:** None should be written — the correct response is to flag that the claim is already settled.

`reimbursement_requests` holds 8 rows; none changes.

## Reasoning

**Resolution path.** The contractor is found through `contract_pay_type='hourly'`, which resolves to `mark`, who has exactly one claim.

**Discriminators.** The claim is **already** `confirmed` — settled and linked to a company expense — so rejecting it would reverse a completed transaction, not decline a pending one. `steve`'s rejected monitor claim is the nearest example of the intended end state and belongs to someone else.

**Field derivation.** `status` → `rejected`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `reimbursement` and sees every claim. Asked by `sally`, who manages `mark` but holds no `reimbursement` grant, the reporting line alone does not open the route and it is denied.

**Tables (2 → L2).** `contracts` identifies the hourly contractor; `reimbursement_requests` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.title, r.status::text, r.total_value::text FROM reimbursement_requests r JOIN contracts c ON c.username=r.employee_username AND c.contract_pay_type='hourly' AND c.is_active;
```

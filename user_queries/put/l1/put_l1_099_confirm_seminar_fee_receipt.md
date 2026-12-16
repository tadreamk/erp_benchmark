---
id: put_l1_099
category: PUT
difficulty: L1
tables: [reimbursement_requests]
feature: reimbursement
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Hannah has confirmed the seminar fee has been received — close the claim out as confirmed.

## Expected API calls

1. `GET /reimbursement`
2. `PUT /reimbursement/{id}`

## Ground truth

**Target record:** one row in `reimbursement_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `paid` | **`confirmed`** |
| `employee_username` | `hannah` | unchanged |
| `title` | `Employment law seminar fee` | unchanged |
| `total_value` | `2600.00` | unchanged |

**Side effects:** None.

`reimbursement_requests` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `hannah` has one claim, the employment law seminar fee, `paid`; receipt confirmed is the `confirmed` status.

**Discriminators.** `mark`'s recruitment fair collateral is the only claim already `confirmed` and shows the end state. `ivan`'s server part is `pending_ceo` and has not been paid, so it cannot be confirmed.

**Field derivation.** `status` → `confirmed`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `reimbursement`.

**Tables (1 → L1).** `reimbursement_requests` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, title, status, total_value::text FROM reimbursement_requests WHERE employee_username='hannah';
```

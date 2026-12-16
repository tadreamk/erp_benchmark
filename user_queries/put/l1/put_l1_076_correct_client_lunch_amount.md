---
id: put_l1_076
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

Sally's Harbour Group lunch receipt actually came to 1,160 — correct the claimed amount.

## Expected API calls

1. `GET /reimbursement`
2. `PUT /reimbursement/{id}`

## Ground truth

**Target record:** one row in `reimbursement_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `total_value` | `1180.00` | **`1160.00`** |
| `employee_username` | `sally` | unchanged |
| `title` | `Client lunch — Harbour Group` | unchanged |
| `estimated_amount` | `1200.00` | unchanged |
| `status` | `submitted` | unchanged |

**Side effects:** None.

`reimbursement_requests` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** One claim is for the Harbour Group lunch, `sally`'s, `submitted` with a claimed total of 1,180.

**Discriminators.** `estimated_amount` is the pre-approval estimate of 1,200 and must not change — the receipt corrects the claimed total, which is `total_value`. The status stays `submitted`; correcting an amount is not an approval. `hannah`'s seminar fee is the other small claim and is not the subject.

**Field derivation.** `total_value` → `1160.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `reimbursement`.

**Tables (1 → L1).** `reimbursement_requests` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, title, estimated_amount::text, total_value::text, status FROM reimbursement_requests WHERE title ILIKE '%Harbour Group%';
```

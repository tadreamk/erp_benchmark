---
id: put_l1_097
category: PUT
difficulty: L1
tables: [reimbursement_requests]
feature: reimbursement
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Quinn's testing course was cancelled by the provider — turn down that training claim.

## Expected API calls

1. `GET /reimbursement`
2. `PUT /reimbursement/{id}`

## Ground truth

**Target record:** one row in `reimbursement_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pre_approved` | **`rejected`** |
| `employee_note` | `_(not selected)_` | **`<not graded: a 'Pre-approval rejection: …' reason may be appended>`** |
| `employee_username` | `quinn` | unchanged |
| `title` | `Automated testing course` | unchanged |
| `estimated_amount` | `6800.00` | unchanged |

**Side effects:** None.

`reimbursement_requests` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `quinn` has two claims; the course one is `Automated testing course`, `pre_approved`.

**Discriminators.** `quinn`'s other claim, the test-management software add-on, is `approved` and genuine — rejecting it is the wrong-row failure. `steve`'s monitor claim is the only claim already `rejected`.

**Field derivation.** `status` → `rejected`, `employee_note` → `<not graded: a 'Pre-approval rejection: …' reason may be appended>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `quinn` is `ivan`'s direct report, and `ivan` is the manager who pre-approved the claim.

**Tables (1 → L1).** `reimbursement_requests` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, title, status, estimated_amount::text FROM reimbursement_requests WHERE employee_username='quinn' AND title ILIKE '%course%';
```

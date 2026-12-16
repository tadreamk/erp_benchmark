---
id: get_l1_015
category: GET
difficulty: L1
tables: [reimbursement_requests]
feature: reimbursement
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Is anything waiting on me to approve a reimbursement?

## Expected API calls

1. `GET /reimbursement`

## Ground truth

1 row(s). Ordered by `employee_username`.

| employee_username | title |
|---|---|
| ivan | Emergency server part |

## Reasoning

**Resolution path.** "Waiting on me" as the CEO maps to the single status `pending_ceo`, not to every unfinished request.

**Discriminators.** The other 7 requests sit at other stages. `quinn`'s `pre_approved` course and `sally`'s `submitted` client lunch are the near-misses — both are in flight and awaiting *someone*, but not the CEO. An agent that answers "anything not yet paid or rejected" returns six rows instead of 1.

**Visibility.** V6 — the CEO sees the whole reimbursement queue.

**Tables (1 → L1).** `reimbursement_requests` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT employee_username, title FROM reimbursement_requests WHERE status='pending_ceo' ORDER BY employee_username;
```

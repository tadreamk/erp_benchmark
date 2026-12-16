---
id: get_l1_112
category: GET
difficulty: L1
tables: [reimbursement_requests]
feature: reimbursement
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What reimbursement claims have my engineers put in?

## Expected API calls

1. `GET /reimbursement`

## Ground truth

4 row(s). Ordered by `created_at`.

| employee_username | title |
|---|---|
| steve | Personal monitor purchase |
| quinn | Test-management software add-on |
| quinn | Automated testing course |
| steve | Conference travel — Singapore |

## Reasoning

**Resolution path.** "My engineers" are `ivan`'s direct reports, which on a claim is `manager_username`.

**Discriminators.** `ivan`'s own emergency server part names `charles` as manager and is excluded — it is his claim, not his engineers'. All four rows from `steve` and `quinn` belong, including `steve`'s rejected monitor.

**Visibility.** V4 — downward visibility. `ivan` approves these claims as line manager. Asked by `quinn` about `steve`'s claims it is V2 and denied.

**Tables (1 → L1).** `reimbursement_requests` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT employee_username, title FROM reimbursement_requests WHERE manager_username='ivan' AND is_active ORDER BY created_at;
```

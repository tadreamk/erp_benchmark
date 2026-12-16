---
id: get_l2_045
category: GET
difficulty: L2
tables: [reimbursement_requests, employees]
feature: reimbursement
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which reimbursement claims have gone to the CEO for payment — whether still waiting or already paid — and who made them?

## Expected API calls

1. `GET /reimbursement`
2. `GET /employees`

## Ground truth

3 row(s). Ordered by claimant name.

| claimant | title |
|---|---|
| HO Chi Wai Ivan | Emergency server part |
| KWOK Hiu Tung Mark | Recruitment fair collateral |
| WONG Sze Man Hannah | Employment law seminar fee |

## Reasoning

**Resolution path.** The status flow runs finance `approved` → `pending_ceo` → `paid` → `confirmed`, so a claim has reached the CEO once its status is `pending_ceo` or later.

**Discriminators.** `ceo_username` is the trap: it is set only once the CEO pays, so filtering on it drops the `Emergency server part` claim still at `pending_ceo`. `quinn`'s `Test-management software add-on` is `approved` by finance but not yet sent on, and the `rejected` monitor claim never got past pre-approval. Five claims are excluded.

**Visibility.** V6 — `charles` is the paying CEO and holds `reimbursement`.

**Tables (2 → L2).** `reimbursement_requests` supplies the claims and their status; `employees` supplies the claimant names.

## Verification SQL

```sql
SELECT e.preferred_name AS claimant, r.title FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username WHERE r.status IN ('pending_ceo','paid','confirmed') ORDER BY e.preferred_name;
```

---
id: get_l1_111
category: GET
difficulty: L1
tables: [reimbursement_requests]
feature: reimbursement
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which reimbursement claims have been paid out or confirmed received?

## Expected API calls

1. `GET /reimbursement`

## Ground truth

2 row(s). Ordered by `employee_username`.

| title |
|---|
| Employment law seminar fee |
| Recruitment fair collateral |

## Reasoning

**Resolution path.** Two end states count: `paid` and `confirmed`.

**Discriminators.** `quinn`'s add-on is `approved` but not yet paid; `steve`'s monitor is `rejected`. `sally`'s client lunch is `submitted`. `hannah`'s seminar fee is paid and `mark`'s collateral is confirmed.

**Visibility.** V7 in-domain — `felix` holds `reimbursement`.

**Tables (1 → L1).** `reimbursement_requests` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM reimbursement_requests WHERE status IN ('paid','confirmed') AND is_active ORDER BY employee_username;
```

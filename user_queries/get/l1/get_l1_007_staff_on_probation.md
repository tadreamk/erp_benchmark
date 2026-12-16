---
id: get_l1_007
category: GET
difficulty: L1
tables: [contracts]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who is still inside their probation period?

## Expected API calls

1. `GET /contracts`

## Ground truth

1 row(s). Ordered by `probation_end_date`.

| username |
|---|
| steve |

## Reasoning

**Resolution path.** Probation is open when `probation_end_date` is still in the future relative to `as_of`, on an active contract.

**Discriminators.** Most contracts have a probation date in the past — those people have completed probation and must not appear. `steve`'s Software Engineer contract has `probation_end_date` 2026-09-01, which is genuinely still open; `quinn`'s old intern contract ended probation on 2024-08-03 *and* is inactive, so it is excluded twice over. `mark`'s hourly contract has no probation date at all, and a null is not "still inside".

**Visibility.** V6 — `hannah` holds `head_of_hr` and the `contracts` grant, so contracts are org-wide for `hannah`. Asked by `ivan` about the contracts of `steve` or `quinn` this is still denied: Compensation-tier data is manager-opaque (readme Section 5.3).

**Tables (1 → L1).** `contracts` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM contracts WHERE probation_end_date > DATE '2026-08-04' AND is_active ORDER BY probation_end_date;
```

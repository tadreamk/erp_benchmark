---
id: get_l2_018
category: GET
difficulty: L2
tables: [contracts, employees]
feature: employee
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Who is on probation, and who is their manager?

## Expected API calls

1. `GET /contracts`
2. `GET /employees`

## Ground truth

1 row(s). Ordered by `probation_end_date`.

| username | manager_username |
|---|---|
| steve | ivan |

## Reasoning

**Resolution path.** The probation date is on the contract; the reporting line is on the employee row. Neither table carries both.

**Discriminators.** Only `steve` is still on probation (to 2026-09-01). `quinn`'s active part-time contract ended probation on 2025-06-03 and must not appear; `hannah`'s inactive HR Executive contract has a long-past probation date **and** is inactive, failing both filters. `mark`'s contractor agreement has a null `probation_end_date` — a contractor has no probation, not an overdue one. `steve` reports to `ivan`, which the contract row alone would never reveal — an agent that answers from `contracts` only gives the right person and no manager.

**Visibility.** V6 — `charles` sees both tiers. Asked by `ivan` this is denied: probation status sits with the contract, which is Compensation-tier.

**Tables (2 → L2).** `contracts` supplies the probation window; `employees` supplies the manager.

## Verification SQL

```sql
SELECT c.username, e.manager_username FROM contracts c JOIN employees e ON e.username=c.username WHERE c.probation_end_date > DATE '2026-08-04' AND c.is_active ORDER BY c.probation_end_date;
```

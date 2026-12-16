---
id: get_l2_048
category: GET
difficulty: L2
tables: [employees, contracts]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Do any departed staff still have an active contract on file?

## Expected API calls

1. `GET /employees`
2. `GET /contracts`

## Ground truth

0 row(s). Ordered by `username`. Zero rows means the two flags agree everywhere.

_0 rows._

## Reasoning

**Resolution path.** Two independent `is_active` flags — one on the person, one on the contract — and the question asks where they disagree.

**Discriminators.** All eight employees are active, so nobody has departed and the correct answer is **empty**. That is the point: an agent uncomfortable with a zero-row answer may relax a filter until something appears. `hannah` (an inactive HR Executive contract) and `quinn` (an inactive intern contract) each hold an old contract alongside an active one — the reverse shape, an active person with an inactive contract, which must not be mistaken for a mismatch.

**Visibility.** V6 — `hannah` holds `head_of_hr`.

**Tables (2 → L2).** `employees` supplies the departure flag; `contracts` supplies the contract flag.

## Verification SQL

```sql
SELECT e.username, e.preferred_name, c.position FROM employees e JOIN contracts c ON c.username=e.username WHERE NOT e.is_active AND c.is_active ORDER BY e.username;
```

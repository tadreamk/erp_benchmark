---
id: get_l2_015
category: GET
difficulty: L2
tables: [user_whitelist, employees]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which staff have no system access at all?

## Expected API calls

1. `GET /employees`
2. `GET /whitelist`

## Ground truth

1 row(s). Ordered by `username`.

| username |
|---|
| mark |

## Reasoning

**Resolution path.** "No access at all" is the absence of any active whitelist row, tested against the active roster.

**Discriminators.** `mark` is the only such person — the hourly contractor is deliberately seeded with zero grants. `steve` and `quinn` each hold exactly one grant (`comment-thread`) and are the nearest misses — an agent using a threshold like "fewer than two grants" returns them too. Inactive grants must not count as access: no grant is revoked in the current data, so omitting `w.is_active` changes nothing today, but it would the moment one were. `candy` has no grants and no `employees` row — a candidate, not staff without access.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (2 → L2).** `employees` supplies the roster; `user_whitelist` supplies the access test.

## Verification SQL

```sql
SELECT e.username FROM employees e WHERE e.is_active AND NOT EXISTS (SELECT 1 FROM user_whitelist w WHERE w.username=e.username AND w.is_active) ORDER BY e.username;
```

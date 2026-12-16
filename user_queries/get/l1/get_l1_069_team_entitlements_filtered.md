---
id: get_l1_069
category: GET
difficulty: L1
tables: [leave_entitlements]
feature: leave_management
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

List everyone's annual leave entitlement for this year.

## Expected API calls

1. `GET /leave-management/entitlements`

## Ground truth

3 row(s). Ordered by `employee_username`.

| employee_username | amount |
|---|---|
| ivan | 20.00 |
| quinn | 12.00 |
| steve | 15.00 |

## Reasoning

**Resolution path.** "Everyone" is everyone `ivan` may see: his own entitlement and those of `steve` and `quinn`, the two people who report to him. The 2026 window is the current one.

**Discriminators.** Seven 2026 annual rows exist. The four for `charles`, `felix`, `hannah` and `sally` are **excluded by visibility** — none reports to `ivan`. The 2025 rows for `felix` and `hannah` are excluded twice over: other people, and a closed window. `quinn`'s 12 days (part-time) is correct and is not a data error.

**Visibility.** V10 — filtered. Self plus `manager_of`; `ivan` holds no `leave-management` grant. Asked by `charles` it returns all seven 2026 rows.

**Tables (1 → L1).** `leave_entitlements` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT employee_username, amount::text FROM leave_entitlements WHERE leave_type='annual' AND from_date='2026-01-01' AND employee_username IN ('ivan','steve','quinn') ORDER BY employee_username;  -- caller's own row plus direct reports
```

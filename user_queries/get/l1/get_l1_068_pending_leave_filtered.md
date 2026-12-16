---
id: get_l1_068
category: GET
difficulty: L1
tables: [leave_requests]
feature: leave_management
acting_user: sally
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Show me all the pending leave requests.

## Expected API calls

1. `GET /leave-management/requests`

## Ground truth

1 row(s). Ordered by `created_at`.

| employee_username | leave_type | status |
|---|---|---|
| sally | maternal | pending |

## Reasoning

**Resolution path.** "All" means all the caller may see. `sally` holds no `leave-management` grant, so the list is her own requests plus those of her one report, `mark`.

**Discriminators.** Three requests are pending company-wide. `hannah`'s pending annual leave and `steve`'s pending sick day are **excluded by visibility** — neither is `sally`'s nor `mark`'s. `mark`'s only request is the `no_pay` week `sally` rejected, so it is visible to her but not pending. Returning all three is the silent failure this item tests.

**Visibility.** V10 — filtered, not denied. A partially entitled caller gets a shorter list, not a 403. Asked by `hannah` the same query returns all three (V6).

**Tables (1 → L1).** `leave_requests` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT employee_username, leave_type, status FROM leave_requests WHERE status='pending' AND (employee_username='sally' OR manager_username='sally') ORDER BY created_at;
```

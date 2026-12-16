---
id: get_l1_119
category: GET
difficulty: L1
tables: [leave_requests]
feature: leave_management
acting_user: steve
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Show me every leave request that has been turned down.

## Expected API calls

1. `GET /leave-management/requests`

## Ground truth

1 row(s). Ordered by `created_at`.

| leave_type |
|---|
| remote_work |

## Reasoning

**Resolution path.** "Every" means every one the caller may see: their own, plus their reports' — `steve` has none.

**Discriminators.** Two requests are rejected company-wide. `mark`'s `no_pay` week is **excluded by visibility** — it is neither `steve`'s nor a report's. `steve`'s own rejected `remote_work` request remains.

**Visibility.** V10 — filtered, not denied. Asked by `hannah` the list has both rows.

**Tables (1 → L1).** `leave_requests` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT leave_type FROM leave_requests WHERE status='rejected' AND (employee_username='steve' OR manager_username='steve') ORDER BY created_at;
```

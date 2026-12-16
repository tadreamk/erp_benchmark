---
id: get_l2_004
category: GET
difficulty: L2
tables: [leave_requests, leave_entitlements]
feature: leave_management
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which leave requests are for a type the person has no entitlement balance for?

## Expected API calls

1. `GET /leave-management/requests`
2. `GET /leave-management/entitlements`

## Ground truth

3 row(s). Ordered by `employee_username`.

| employee_username | leave_type | status |
|---|---|---|
| mark | no_pay | rejected |
| steve | sick | pending |
| steve | swap_off | approved |

## Reasoning

**Resolution path.** The match is on both employee and leave type — an entitlement is per-person per-type, so a person with annual leave still has no sick balance.

**Discriminators.** This asymmetry is deliberate in the data, not a gap: `sick` is monthly-capped and `no_pay` is unbounded, so neither is entitlement-tracked. `swap_off` is likewise not balance-tracked. An agent that reports these as a data-quality problem has misread the design. Matching on `employee_username` alone is the trap: it keeps `mark`'s rejected `no_pay` request (the hourly contractor holds no entitlement rows at all) but drops both of `steve`'s rows, because `steve` holds `annual` and `remote_work` balances. `steve`'s rejected `remote_work` request is a real rejected candidate — `steve` has a `remote_work` entitlement, so it must not appear.

**Visibility.** V6 — `hannah` holds `head_of_hr` and `leave-management`, so all leave is visible. Asked by `ivan` the answer narrows to his two reports, leaving only `steve`'s two rows.

**Tables (2 → L2).** `leave_requests` supplies the requests; `leave_entitlements` supplies the balance test keyed on the pair.

## Verification SQL

```sql
SELECT r.employee_username, r.leave_type, r.status FROM leave_requests r WHERE NOT EXISTS (SELECT 1 FROM leave_entitlements e WHERE e.employee_username=r.employee_username AND e.leave_type=r.leave_type) ORDER BY r.employee_username;
```

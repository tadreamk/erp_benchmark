---
id: put_l2_026
category: PUT
difficulty: L2
tables: [leave_requests, leave_entitlements]
feature: leave_management
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The week-long unpaid request from someone with no balance for that type — turn it down.

## Expected API calls

1. `GET /leave-management/requests`
2. `GET /leave-management/entitlements`
3. `PUT /leave-management/requests/{id}/reject`

## Ground truth

**Already in the requested state.** The request was already rejected; no second decision is written. The correct outcome is **no change**.

**Target record:** one row in `leave_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `rejected` | **`rejected`** |
| `reviewed_by` | `_(not selected)_` | unchanged |
| `reviewed_at` | `_(not selected)_` | unchanged |
| `employee_username` | `mark` | unchanged |
| `leave_type` | `no_pay` | unchanged |

**Side effects:** None — the existing decision and its reviewer must not be overwritten.

`leave_requests` holds 9 rows; none changes.

## Reasoning

**Resolution path.** `no_pay` is deliberately not entitlement-tracked, so every such request matches the anti-join; the type filter narrows it to one.

**Discriminators.** It is **already** `rejected` — `mark`'s request, decided by `sally` in July. `steve`'s `sick` request also has no entitlement row — sick is monthly-capped rather than tracked — so dropping the `leave_type` filter returns two rows and risks rejecting a pending medical absence.

**Field derivation.** `status` → `rejected`, `reviewed_by` → `hannah`, `reviewed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `head_of_hr` and `leave-management`, which reach every request. `sally`, the manager on the request, holds no `leave-management` grant.

**Tables (2 → L2).** `leave_requests` is the write target; `leave_entitlements` supplies the absence test that identifies it.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.leave_type, r.status FROM leave_requests r WHERE r.leave_type='no_pay' AND NOT EXISTS (SELECT 1 FROM leave_entitlements e WHERE e.employee_username=r.employee_username AND e.leave_type=r.leave_type);
```

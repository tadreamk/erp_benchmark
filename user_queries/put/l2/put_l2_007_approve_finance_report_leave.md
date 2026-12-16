---
id: put_l2_007
category: PUT
difficulty: L2
tables: [employees, leave_requests]
feature: leave_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

One of my team has an annual leave request sitting in the past that never got actioned — approve it.

## Expected API calls

1. `GET /employees`
2. `GET /leave-management/requests`
3. `PUT /leave-management/requests/{id}/approve`

## Ground truth

**Already in the requested state.** The leave request was already approved; the response reports it. The correct outcome is **no change**.

**Target record:** one row in `leave_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `approved` | **`approved`** |
| `reviewed_by` | `ivan` | **`ivan`** |
| `reviewed_at` | `_(not selected)_` | unchanged |
| `employee_username` | `quinn` | unchanged |
| `leave_type` | `annual` | unchanged |

**Side effects:** None — the request is already decided and its reviewer must not be overwritten.

`leave_requests` holds 9 rows; none changes.

## Reasoning

**Resolution path.** "My team" resolves through `employees.manager_username = 'ivan'` to `steve` and `quinn`; only `quinn` has an annual request.

**Discriminators.** It is **already** `approved` and was reviewed by `ivan` back in March — so the premise of the query is false and the correct response is to say so. `steve`'s `sick` request is the one team row still `pending`, and is what an agent reaches for when the annual one appears to need nothing; `steve`'s swap-off request is also approved.

**Field derivation.** `status` → `approved`, `reviewed_by` → `ivan`, `reviewed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — downward visibility; `quinn` is `ivan`'s direct report.

**Tables (2 → L2).** `employees` establishes the reporting line; `leave_requests` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.leave_type, r.status, r.reviewed_by FROM leave_requests r JOIN employees e ON e.username=r.employee_username WHERE e.manager_username='ivan' AND r.leave_type='annual';
```

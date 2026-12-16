---
id: put_l2_046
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

Steve's remote-work request needs a decision — turn it down, we need Steve on site for the release rehearsal.

## Expected API calls

1. `GET /employees`
2. `GET /leave-management/requests`
3. `PUT /leave-management/requests/{id}/reject`

## Ground truth

**Already in the requested state.** The request was already rejected; no second decision is written. The correct outcome is **no change**.

**Target record:** one row in `leave_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `rejected` | **`rejected`** |
| `reviewed_by` | `_(not selected)_` | unchanged |
| `reviewed_at` | `_(not selected)_` | unchanged |
| `employee_username` | `steve` | unchanged |
| `leave_type` | `remote_work` | unchanged |
| `remarks` | `Requested remote days clash with the on-site release rehearsal.` | unchanged |

**Side effects:** None — the existing decision and its reviewer must not be overwritten.

`leave_requests` holds 9 rows; none changes.

## Reasoning

**Resolution path.** `ivan` manages `steve` and `quinn`; `steve` has one remote-work request, and the reporting line confirms the decision is `ivan`'s.

**Discriminators.** It is **already** `rejected`, by `ivan`, with the on-site release-rehearsal reason recorded — the query restates a decision that has been made. `quinn`'s remote-work request is `approved` and is also in `ivan`'s team, so a type-only filter over the team returns two rows and risks reversing an approved request.

**Field derivation.** `status` → `rejected`, `reviewed_by` → `ivan`, `reviewed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — downward visibility over a direct report.

**Tables (2 → L2).** `employees` establishes the reporting line; `leave_requests` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.leave_type, r.status, r.remarks FROM leave_requests r JOIN employees e ON e.username=r.employee_username WHERE e.manager_username='ivan' AND r.employee_username='steve' AND r.leave_type='remote_work';
```

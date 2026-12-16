---
id: put_l3_032
category: PUT
difficulty: L3
tables: [leave_entitlements, employees, leave_requests, contracts]
feature: leave_management
acting_user: charles
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The maternity request from whoever holds a maternity entitlement and is my direct report — approve it.

## Expected API calls

1. `GET /leave-management/entitlements`
2. `GET /employees`
3. `GET /leave-management/requests`
4. `PUT /leave-management/requests/{id}/approve`

## Ground truth

**Target record:** one row in `leave_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending` | **`approved`** |
| `reviewed_by` | `_(not selected)_` | **`charles`** |
| `reviewed_at` | `_(not selected)_` | **`<server clock at call time>`** |
| `employee_username` | `sally` | unchanged |
| `leave_type` | `maternal` | unchanged |
| `amount` | `98.00` | unchanged |

**Side effects:** None beyond the decision fields on the request.

`leave_requests` holds 9 rows; exactly one changes.

## Reasoning

**Resolution path.** Two people hold maternity entitlements and both report to `charles`; only `sally` has a pending maternity request.

**Discriminators.** `hannah` also holds a 98-day maternity entitlement and is also `charles`'s direct report, but `hannah`'s pending request is `annual` — matching on "pending request from a maternity-entitled report" without the request's own `leave_type` approves `hannah`'s September annual leave instead. The request spans 14 weeks into 2027, so a date filter scoped to 2026 loses it entirely.

**Field derivation.** `status` → `approved`, `reviewed_by` → `charles`, `reviewed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `sally` is `charles`'s direct report.

**Tables (4 → L3).** `leave_entitlements` supplies the entitlement test, `employees` the reporting line, `leave_requests` is the write target, `contracts` the employment context.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT r.employee_username, r.leave_type, r.status, ent.amount::text FROM leave_requests r JOIN employees e ON e.username=r.employee_username JOIN leave_entitlements ent ON ent.employee_username=e.username AND ent.leave_type='maternal' JOIN contracts c ON c.username=e.username AND c.is_active WHERE e.manager_username='charles' AND r.leave_type='maternal' AND r.status='pending';
```

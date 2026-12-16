---
id: put_l1_071
category: PUT
difficulty: L1
tables: [leave_requests]
feature: leave_management
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Approve every pending leave request I can see.

## Expected API calls

1. `GET /leave-management/requests (narrowed to own + direct reports)`
2. `PUT /leave-management/requests/{id}/approve`

## Ground truth

**Target record:** one row in `leave_requests`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending` | **`approved`** |
| `reviewed_by` | `NULL` | **`ivan`** |
| `reviewed_at` | `NULL` | **`<server clock at call time>`** |
| `employee_username` | `steve` | unchanged |
| `leave_type` | `sick` | unchanged |
| `manager_username` | `ivan` | unchanged |

**Side effects:** None beyond the decision fields on the request. `hannah`'s and `sally`'s requests are unchanged.

`leave_requests` holds 9 rows; exactly one changes.

## Reasoning

**Resolution path.** The list endpoint returns `ivan`'s own requests plus those of `steve` and `quinn`; of those, one is `pending` — `steve`'s sick day.

**Discriminators.** Three requests are pending company-wide. `hannah`'s September annual leave and `sally`'s maternity leave are also pending, but both report to `charles` and do not appear in `ivan`'s list — approving them would mean acting outside the visible set. `quinn`'s two requests are already approved.

**Field derivation.** `status` → `approved`, `reviewed_by` → `ivan`, `reviewed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V10 — the list is narrowed, not refused. The correct write covers exactly the one pending row `ivan` can see; the two invisible pending rows must stay `pending`.

**Tables (1 → L1).** `leave_requests` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, leave_type, status, coalesce(reviewed_by,'NULL') AS reviewed_by, coalesce(reviewed_at::text,'NULL') AS reviewed_at, manager_username FROM leave_requests WHERE status='pending' AND (employee_username='ivan' OR manager_username='ivan');
```

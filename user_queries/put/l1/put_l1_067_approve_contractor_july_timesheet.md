---
id: put_l1_067
category: PUT
difficulty: L1
tables: [timesheet_workflows]
feature: timesheet
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Mark's July hours look right to me — approve the timesheet he submitted.

## Expected API calls

1. `GET /timesheet`
2. `PUT /timesheet/{id}/approve`

## Ground truth

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `submitted` | **`manager_approved`** |
| `approved_by_username` | `NULL` | **`sally`** |
| `approved_at` | `NULL` | **`<server clock at call time>`** |
| `employee_username` | `mark` | unchanged |
| `period_month` | `2026-07` | unchanged |
| `total_hours` | `22.50` | unchanged |

**Side effects:** A `timesheet_approved` notification fires to `mark`.

`timesheet_workflows` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** `mark` has six timesheets and exactly one is `submitted`, the July cycle.

**Discriminators.** The June timesheet is **already** `manager_approved` by `sally`; approving it again is a no-op. The August row is `pending_entry` with zero hours — nothing to approve. Moving July straight to `confirmed` would skip Finance's step.

**Field derivation.** `status` → `manager_approved`, `approved_by_username` → `sally`, `approved_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `mark` is `sally`'s direct report, and timesheet approval is the line manager's step. `sally` approved three of `mark`'s earlier timesheets the same way.

**Tables (1 → L1).** `timesheet_workflows` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, period_month, status::text, total_hours::text, coalesce(approved_by_username,'NULL') AS approved_by_username, coalesce(approved_at::text,'NULL') AS approved_at FROM timesheet_workflows WHERE employee_username='mark' AND status='submitted';
```

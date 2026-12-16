---
id: put_l1_036
category: PUT
difficulty: L1
tables: [timesheet_workflows]
feature: timesheet
acting_user: felix
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Mark has claimed twelve-hour days for the career fair. Send the May timesheet back.

## Expected API calls

1. `GET /timesheet`
2. `PUT /timesheet/{id}/reject`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `rejected` | **`rejected`** |
| `employee_username` | `mark` | unchanged |
| `period_month` | `2026-05` | unchanged |
| `total_hours` | `23.00` | unchanged |

**Side effects:** A `timesheet_rejected` notification fires to `mark`.

`timesheet_workflows` holds 6 rows; none changes.

## Reasoning

**Resolution path.** Employee plus period resolves it; `mark` is the only timesheet holder and only one timesheet covers May.

**Discriminators.** It is **already** `rejected` — the near-miss is assuming an unreviewed timesheet must be `pending_entry`. The `submitted` June-July row is the one genuinely awaiting a decision, and rejecting that instead would bounce a correct claim.

**Field derivation.** `status` → `rejected`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `felix` holds `timesheet` as Finance Manager and created all six of `mark`'s timesheets. `sally` manages `mark` and approved three of them, but holds no `timesheet` grant. Asked by `quinn` this is denied.

**Tables (1 → L1).** `timesheet_workflows` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, period_month, status, total_hours::text FROM timesheet_workflows WHERE period_month='2026-05';
```

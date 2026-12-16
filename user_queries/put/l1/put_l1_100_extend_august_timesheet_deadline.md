---
id: put_l1_100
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

Mark is out at client sites at the start of September — give Mark until 10 September to submit the August hours.

## Expected API calls

1. `GET /timesheet`
2. `PUT /timesheet/{id}`

## Ground truth

**Target record:** one row in `timesheet_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `submission_deadline` | `2026-09-05` | **`2026-09-10`** |
| `employee_username` | `mark` | unchanged |
| `period_month` | `2026-08` | unchanged |
| `status` | `pending_entry` | unchanged |

**Side effects:** None.

`timesheet_workflows` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** `mark`'s August timesheet is `pending_entry` with a 5 September deadline.

**Discriminators.** The July timesheet is `submitted` and its deadline has passed — moving that one changes nothing useful. The status must stay `pending_entry`; the request extends the window, it does not submit anything.

**Field derivation.** `submission_deadline` → `2026-09-10`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V4 — `mark` is `sally`'s direct report, and `sally` approves `mark`'s timesheets.

**Tables (1 → L1).** `timesheet_workflows` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, period_month, status, submission_deadline::text FROM timesheet_workflows WHERE employee_username='mark' AND period_month='2026-08';
```

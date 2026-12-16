---
id: put_l1_073
category: PUT
difficulty: L1
tables: [contracts]
feature: employee
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Mark has been doing well with clients — give him three remote days a week on his contract.

## Expected API calls

1. `GET /contracts`
2. `PUT /contracts/{id}`

## Ground truth

**Target record:** one row in `contracts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `remote_work_days` | `2` | **`3`** |
| `username` | `mark` | unchanged |
| `position` | `Sales & Marketing Executive (Contract)` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None.

`contracts` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** `mark` has one contract, active, with two remote days.

**Discriminators.** `hannah` and `quinn` each also hold an inactive older contract; `mark` does not, but an agent that drops the `is_active` filter for other people learns the wrong habit here. Pay, leave days and contract dates must not move — only `remote_work_days` is named.

**Field derivation.** `remote_work_days` → `3`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V5 — skip-level: `mark` reports to `sally`, who reports to `charles`, and `manager_of` stops at `sally`. The access comes from `charles`'s `contracts` grant, not from the chain; the Compensation tier would be closed to `sally` in any case.

**Tables (1 → L1).** `contracts` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, position, remote_work_days::text, is_active::text FROM contracts WHERE username='mark' AND is_active;
```

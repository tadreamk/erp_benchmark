---
id: put_l1_040
category: PUT
difficulty: L1
tables: [leave_entitlements]
feature: leave_management
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Quinn moved from part-time to four days a week — put the 2026 annual entitlement up to 15 days.

## Expected API calls

1. `GET /leave-management/entitlements`
2. `PUT /leave-management/entitlements/{id}`

## Ground truth

**Target record:** one row in `leave_entitlements`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `amount` | `12.00` | **`15.00`** |
| `employee_username` | `quinn` | unchanged |
| `leave_type` | `annual` | unchanged |
| `from_date` | `2026-01-01` | unchanged |

**Side effects:** None. Approved leave already taken against the old figure is not recalculated. Raising `contracts`.annual_leave_days on `quinn`'s contract to match is also acceptable and is not graded.

`leave_entitlements` holds 17 rows; exactly one changes.

## Reasoning

**Resolution path.** Employee plus leave type plus the 2026 window resolves one row; `quinn` currently has 12 days as a part-timer.

**Discriminators.** `quinn` also holds a `remote_work` entitlement of 24 days — the wrong row, and raising that would grant remote days rather than leave. Two closed 2025 `annual` windows exist for `hannah` and `felix`; historical windows must never be edited.

**Field derivation.** `amount` → `15.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `head_of_hr`. `quinn` could read their own entitlement (V1) but not change it.

**Tables (1 → L1).** `leave_entitlements` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, leave_type, amount::text, from_date::text FROM leave_entitlements WHERE employee_username='quinn' AND leave_type='annual';
```

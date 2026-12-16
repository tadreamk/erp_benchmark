---
id: put_l1_085
category: PUT
difficulty: L1
tables: [contracts]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Quinn is moving to the new Kowloon East office — change the work location on Quinn's contract to Kowloon East Office.

## Expected API calls

1. `GET /contracts`
2. `PUT /contracts/{id}`

## Ground truth

**Target record:** one row in `contracts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `work_location` | `Head Office — Quarry Bay` | **`Kowloon East Office`** |
| `username` | `quinn` | unchanged |
| `position` | `Quality Assurance Engineer` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None.

`contracts` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** `quinn` has two contracts; the `is_active` filter leaves the current Quality Assurance Engineer one.

**Discriminators.** `quinn`'s old intern contract is inactive and also says Quarry Bay; changing it rewrites a closed record. Every other contract is at the Quarry Bay head office, so the change must touch exactly one row.

**Field derivation.** `work_location` → `Kowloon East Office`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `head_of_hr` and the `contracts` grant.

**Tables (1 → L1).** `contracts` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, position, work_location, is_active::text FROM contracts WHERE username='quinn' AND is_active;
```

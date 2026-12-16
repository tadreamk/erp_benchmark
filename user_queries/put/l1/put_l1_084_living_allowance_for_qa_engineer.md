---
id: put_l1_084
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

Quinn is relocating for the role — add a living allowance of 2,000 a month to Quinn's contract.

## Expected API calls

1. `GET /contracts`
2. `PUT /contracts/{id}`

## Ground truth

**Target record:** one row in `contracts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `living_allowance` | `NULL` | **`2000.00`** |
| `username` | `quinn` | unchanged |
| `position` | `Quality Assurance Engineer` | unchanged |
| `monthly_salary` | `28000.00` | unchanged |
| `is_active` | `true` | unchanged |

**Side effects:** None.

`contracts` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** `quinn` has two contracts; the active one is the Quality Assurance Engineer contract, with no living allowance.

**Discriminators.** `quinn`'s old intern contract is inactive and also has none — writing to it changes a closed record. `steve` already receives exactly 2,000, which is where the figure is likely to come from, and is not the subject. Adding 2,000 to `monthly_salary` instead would turn a relocation benefit into a pay rise.

**Field derivation.** `living_allowance` → `2000.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V5 — skip-level: `quinn` reports to `ivan`, who reports to `charles`. The access comes from `charles`'s `contracts` grant, not from the chain.

**Tables (1 → L1).** `contracts` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, position, monthly_salary::text, coalesce(living_allowance::text,'NULL') AS living_allowance, is_active::text FROM contracts WHERE username='quinn' AND is_active;
```

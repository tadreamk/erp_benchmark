---
id: put_l1_064
category: PUT
difficulty: L1
tables: [employee_personal_particular]
feature: personal_particulars
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Ivan has moved house — his address is now Flat 3B, Tower 2, LOHAS Park, Tseung Kwan O, New Territories.

## Expected API calls

1. `GET /personal-particulars`
2. `PUT /personal-particulars/{id}`

## Ground truth

**Target record:** one row in `employee_personal_particular`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `residential_address` | `Room 1502, Grandview Garden, Tsuen Wan, New Territories` | **`Flat 3B, Tower 2, LOHAS Park, Tseung Kwan O, New Territories`** |
| `username` | `ivan` | unchanged |
| `mobile_phone` | `+852 5100 0004` | unchanged |

**Side effects:** None.

`employee_personal_particular` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** The employee resolves one row; `residential_address` is the field named.

**Discriminators.** `quinn` also lives in Tseung Kwan O, at Marina Court — an agent matching on the district edits the wrong person. The mobile number and personal email are not part of the request and must not move.

**Field derivation.** `residential_address` → `Flat 3B, Tower 2, LOHAS Park, Tseung Kwan O, New Territories`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — the Personal tier is self-or-HR; `hannah` holds `personal-particulars` as head of HR.

**Tables (1 → L1).** `employee_personal_particular` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, residential_address, mobile_phone FROM employee_personal_particular WHERE username='ivan';
```

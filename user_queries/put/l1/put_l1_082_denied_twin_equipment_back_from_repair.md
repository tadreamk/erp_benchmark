---
id: put_l1_082
category: PUT
difficulty: L1
tables: [equipment_management]
feature: equipment_management
acting_user: felix
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

The on-call handset is back from the repair shop — put it back in the available pool.

## Expected API calls

1. `GET /equipment-management → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `equipment_management` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `category` | `phone` | `phone` |
| `description` | `iPhone 16, 128GB — on-call handset` | `iPhone 16, 128GB — on-call handset` |
| `serial_number` | `SYNP9K4PHN01` | `SYNP9K4PHN01` |
| `status` | `in_repair` | `in_repair` |
| `assigned_username` | `NULL` | `NULL` |

The write the query asked for — `status` → `available` — must not land.

## Reasoning

**Resolution path.** None. `felix` holds `bank-accounts`, `funding-sources`, `expense-management`, `reimbursement`, `payslip`, `timesheet` and `comment-thread`; `equipment-management` is not among them.

**Discriminators.** The handset is the one `in_repair` item and the request is reasonable on its face, which is the point: the same words from `ivan` succeed (`put_l1_001`). `felix` paid for the equipment as Finance, but paying for an asset does not grant the route that manages it.

**Field derivation.** `status` → `available`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain — the Finance head reaching into IT's register.

**Tables (1 → L1).** `equipment_management` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT category, description, serial_number, status, coalesce(assigned_username,'NULL') AS assigned_username FROM equipment_management WHERE status='in_repair';
```

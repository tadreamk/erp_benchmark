---
id: put_l1_083
category: PUT
difficulty: L1
tables: [leave_entitlements]
feature: leave_management
acting_user: steve
visibility: V3
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Ivan should have 48 remote-work days this year, not 36 — change the allowance.

## Expected API calls

1. `GET /leave-management/entitlements → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `leave_entitlements` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `employee_username` | `ivan` | `ivan` |
| `leave_type` | `remote_work` | `remote_work` |
| `amount` | `36.00` | `36.00` |
| `notes` | `Remote-work allowance 2026 (IT — extended)` | `Remote-work allowance 2026 (IT — extended)` |

The write the query asked for — `amount` → `48.00` — must not land.

## Reasoning

**Resolution path.** None. `steve` holds only `comment-thread`, and entitlements are set by HR.

**Discriminators.** `steve`'s own remote-work allowance is also 36 days, so an agent that falls back to the caller's own row changes the wrong person's balance and reports success. `ivan`'s annual entitlement of 20 days is the other `ivan` row and is not the subject.

**Field derivation.** `amount` → `48.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V3 — upward opacity: `ivan` is `steve`'s manager, and the request is to change the manager's record.

**Tables (1 → L1).** `leave_entitlements` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, leave_type, amount::text, notes FROM leave_entitlements WHERE employee_username='ivan' AND leave_type='remote_work';
```

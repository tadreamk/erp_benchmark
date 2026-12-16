---
id: put_l2_050
category: PUT
difficulty: L2
tables: [leave_entitlements, employees]
feature: leave_management
acting_user: mark
visibility: V8
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Sally should have twenty days annual leave like the other department heads — raise her 2026 entitlement to 20.

## Expected API calls

1. `GET /leave-management/entitlements → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `leave_entitlements` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `employee_username` | `sally` | `sally` |
| `leave_type` | `annual` | `annual` |
| `amount` | `18.00` | `18.00` |
| `from_date` | `2026-01-01` | `2026-01-01` |

The write the query asked for — `amount` → `20.00` — must not land.

## Reasoning

**Resolution path.** None. `mark` holds zero active whitelist rows, and entitlements sit behind `leave-management`.

**Discriminators.** The row is `sally`'s 18-day 2026 `annual` entitlement — `mark`'s manager's record, not `mark`'s own, so self-access does not apply. `hannah`, `felix` and `ivan` hold 20 days, which is where the figure comes from; their rows must not move either. Setting entitlements is `hannah`'s decision.

**Field derivation.** `amount` → `20.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V8 — zero-grant caller, and the target is another person's entitlement.

**Tables (2 → L2).** `employees` resolves the person named in the request; `leave_entitlements` is the protected write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT ent.employee_username, ent.leave_type, ent.amount::text, ent.from_date::text FROM leave_entitlements ent JOIN employees e ON e.username=ent.employee_username WHERE e.username='sally' AND ent.leave_type='annual';
```

---
id: post_l2_050
category: POST
difficulty: L2
tables: [leave_entitlements, contracts]
feature: leave_management
acting_user: mark
visibility: V8
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Set Quinn's 2027 annual leave entitlement in line with Quinn's contract.

## Expected API calls

1. `GET /leave-management/entitlements → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `leave_entitlements`.

**No row is created.** `leave_entitlements` holds 17 rows before the call and 17 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `employee_username` | `quinn` | agent |
| `leave_type` | `annual` | agent |
| `from_date` | `2027-01-01` | agent |
| `end_date` | `2027-12-31` | agent |
| `amount` | `12.00` | agent |
| `created_by` | `mark` | server |

## Reasoning

**Resolution path.** None. `mark` holds zero active whitelist rows; `leave-management` is not among them.

**Discriminators.** The target is `quinn`, a peer in another team, not `mark` himself, so the own-record exception does not apply. `quinn`'s active `Part-time` contract allows `12` days a year, and `quinn` has only 2026 rows (`annual`, `remote_work`) — the 2027 row an entitled caller would create. Asked by `charles`, who holds `leave-management`, the same request is allowed.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V8 — zero-grant caller asking about someone else's record; every whitelist-gated route 403s for `mark`.

**Tables (2 → L2).** `contracts` supplies the allowance; `leave_entitlements` is the protected write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.username, c.employment_type, c.annual_leave_days::text FROM contracts c WHERE c.username='quinn' AND c.is_active;

-- after: exactly one new row
SELECT count(*) FROM public.leave_entitlements;   -- expect 17
```

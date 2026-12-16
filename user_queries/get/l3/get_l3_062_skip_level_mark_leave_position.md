---
id: get_l3_062
category: GET
difficulty: L3
tables: [employees, contracts, leave_entitlements, leave_requests]
feature: leave_management
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How much annual leave does Mark's contract give him, what entitlement is on record, and what leave has he asked for?

## Expected API calls

1. `GET /employees`
2. `GET /contracts`
3. `GET /leave-management/entitlements`
4. `GET /leave-management/requests`

## Ground truth

1 row(s). Single row.

| contract_days | annual_entitlement | leave_type | status |
|---|---|---|---|
| 0 | — | no_pay | rejected |

## Reasoning

**Resolution path.** Contract days from the active contract, entitlement from `leave_entitlements` (none here), requests from `leave_requests`.

**Discriminators.** `mark` is the contractor: zero annual days on the contract and **no** entitlement row at all — `—`, not 0. His only request is the `no_pay` week `sally` rejected. `steve`'s 15-day entitlement is the nearest wrong row for an agent that falls back to "the standard" amount.

**Visibility.** V5 — skip-level gap. `mark` → `sally` → `charles`; the chain stops at `sally`. `charles`'s `contracts` and `leave-management` grants reach the rows.

**Tables (4 → L3).** `employees` resolves the person, `contracts` the contractual days, `leave_entitlements` the recorded balance, `leave_requests` the history.

## Verification SQL

```sql
SELECT k.annual_leave_days::text AS contract_days, coalesce((SELECT sum(amount)::text FROM leave_entitlements le WHERE le.employee_username=e.username AND le.leave_type='annual' AND le.from_date='2026-01-01'),'—') AS annual_entitlement, l.leave_type, l.status FROM employees e JOIN contracts k ON k.username=e.username AND k.is_active LEFT JOIN leave_requests l ON l.employee_username=e.username WHERE e.username='mark';
```

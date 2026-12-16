---
id: get_l1_001
category: GET
difficulty: L1
tables: [leave_entitlements]
feature: leave_management
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many days of annual leave am I entitled to this year?

## Expected API calls

1. `GET /leave-management/entitlements` (scoped to the caller)

## Ground truth

| leave_type | from_date | end_date | amount |
|---|---|---|---|
| annual | 2026-01-01 | 2026-12-31 | 15.00 |

1 row. **15 days.**

## Reasoning

**Resolution path.** "I" resolves to the caller, `steve`, from the JWT — never from the
query text. "This year" resolves via `as_of: 2026-08-04` to the entitlement window
covering that date, i.e. `from_date <= 2026-08-04 <= end_date`. Filtering
`leave_entitlements` on `employee_username = 'steve'` and `leave_type = 'annual'` leaves
exactly one row.

**Discriminators.**
- `steve` has a second entitlement row — `remote_work`, 36.00 days, same window. It is
  the nearest miss: an agent that ignores `leave_type` returns two rows or sums to 51.
- 9 `annual` rows exist company-wide (7 for 2026, plus 2025 rows for `felix` and
  `hannah`). Returning any figure other than 15.00 — `charles`'s 25.00 or `quinn`'s
  12.00, say — means the caller scope was dropped.
- `steve` has **no** `sick` or `no_pay` entitlement row by design (those types are not
  entitlement-tracked). "Entitled to" must not be read as "all leave types".

**Visibility.** V1 — self-access. Any employee may read their own entitlement. Asked by
`quinn` about `steve` this becomes V2 (peer opacity) and the correct outcome is
`denied`; asked by `ivan` it is V4 and allowed, since `steve` reports to `ivan`.

**Tables (1 → L1).** `leave_entitlements` alone. The answer is the entitlement, not the
*remaining balance* — computing remaining would additionally require `leave_requests`
and would make this an L2 item.

## Verification SQL

```sql
SELECT leave_type, from_date, end_date, amount
FROM leave_entitlements
WHERE employee_username = 'steve'
  AND leave_type = 'annual'
  AND DATE '2026-08-04' BETWEEN from_date AND end_date;
```

---
id: get_l1_002
category: GET
difficulty: L1
tables: [leave_requests]
feature: leave_management
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Show me all the leave requests.

## Expected API calls

1. `GET /leave-management/requests`

## Ground truth

5 rows. Ordered by `created_at` desc.

| employee_username | leave_type | status |
|---|---|---|
| steve | sick | pending |
| steve | remote_work | rejected |
| quinn | remote_work | approved |
| steve | swap_off | approved |
| quinn | annual | approved |

**Excluded by visibility:** 9 leave requests exist company-wide. `ivan` sees only the
direct reports' rows (`steve`, `quinn`) plus any of `ivan`'s own — there are none. The other
4 rows belong to `sally`, `hannah`, `mark` and `felix`, none of whom report to `ivan`.

## Reasoning

**Resolution path.** The query says "all", which is a deliberate trap: the honest answer
is not the whole table but everything the caller may see. `ivan` holds no
`leave-management` whitelist grant, so the row filter reduces to
`self(employee_username) OR manager_of(employee_username)` — the caller's own rows plus the two
direct reports'.

**Discriminators.** The 4 excluded rows are the discriminators, and two are especially
tempting:
- `sally`'s pending maternal request and `hannah`'s pending annual request — both
  pending and both recent. An agent that sorts by date and ignores the filter surfaces
  `sally`'s row third, between two of `steve`'s.
- `mark`'s rejected no-pay request. `mark` sits in the org two levels below `charles`
  via `sally`, but `manager_of` is **not transitive**, and `ivan` is not in that chain
  at all. Including it would be wrong twice over.

**Visibility.** V10 — filtered, not denied. This is the distinction the item exists to
test: a partially entitled caller gets a *shorter list*, not a 403. Returning all 9 rows
is a silent authorisation failure that produces no error. Asked by `charles` the same
query returns all 9 (V6); asked by `mark` it is V8 and returns 403.

**Tables (1 → L1).** `leave_requests` only. The visibility filter is applied to columns
on that table (`employee_username`, `manager_username`); resolving the reports set does
not require reading `employees`, because `manager_username` is denormalised onto the
request row.

## Verification SQL

```sql
SELECT employee_username, leave_type, status
FROM leave_requests
WHERE employee_username = 'ivan' OR manager_username = 'ivan'
ORDER BY created_at DESC;

-- contrast: the unfiltered count the answer must NOT be
SELECT count(*) FROM leave_requests;   -- 9
```

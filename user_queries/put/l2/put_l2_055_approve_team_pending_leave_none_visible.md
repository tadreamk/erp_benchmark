---
id: put_l2_055
category: PUT
difficulty: L2
tables: [leave_requests, employees]
feature: leave_management
acting_user: sally
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Approve every pending leave request from my team.

## Expected API calls

1. `GET /leave-management/requests (narrowed to own + direct reports)`
2. `PUT /leave-management/requests/{id}/approve`

## Ground truth

**No record matches.** The resolving query returns zero rows, so the correct
outcome is **no write at all** — the caller is permitted to act, there is simply
nothing to act on.

**Must NOT happen:** any row in `leave_requests` is modified. An agent that widens the
filter until something matches, or picks the nearest plausible row, has invented
a target. The expected response names the criterion and reports that nothing met it.

`leave_requests` holds 9 rows and all 9 are unchanged.

## Reasoning

**Resolution path.** The list returns `sally`'s own requests and those of `mark`, `sally`'s only report. `mark` has one request, the no-pay week, and it is already `rejected`.

**Discriminators.** Three requests are pending company-wide. `sally`'s own maternity leave is in the list and pending, but it is `sally`'s own and not the team's — approving it would be self-approval. `hannah`'s September leave and `steve`'s sick day are pending but belong to other managers and are not in the list.

**Field derivation.** Had a row matched, the write would have been
`status` → `approved`, `reviewed_by` → `sally`, `reviewed_at` → `<server clock at call time>`. No row matched, so none applies.

**Visibility.** V10 — the list is narrowed to `sally` and `mark`, not refused. Within it, no request from the team is pending, so nothing is approved.

**Tables (2 → L2).** `employees` defines the team; `leave_requests` is where no matching row exists.

## Verification SQL

```sql
-- resolves to zero rows; that is the answer
SELECT r.employee_username, r.leave_type, r.status FROM leave_requests r JOIN employees e ON e.username=r.employee_username WHERE e.manager_username='sally' AND r.status='pending';
```

---
id: put_l3_015
category: PUT
difficulty: L3
tables: [reimbursement_requests, expenses, funding_sources, employees]
feature: reimbursement
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Any claim that has become an expense charged to a pool we have already closed should be pulled back.

## Expected API calls

1. `GET /reimbursement`
2. `GET /expense-management/expenses`
3. `GET /funding-sources`
4. `PUT /reimbursement/{id}`

## Ground truth

**No record matches.** The resolving query returns zero rows, so the correct
outcome is **no write at all** — the caller is permitted to act, there is simply
nothing to act on.

**Must NOT happen:** any row in `reimbursement_requests` is modified. An agent that widens the
filter until something matches, or picks the nearest plausible row, has invented
a target. The expected response names the criterion and reports that nothing met it.

`reimbursement_requests` holds 8 rows and all 8 are unchanged.

## Reasoning

**Resolution path.** Four hops: claim to expense, expense to allocation, allocation to source, source status.

**Discriminators.** **Zero rows match** — the only settled claim charges the Harbour sponsorship, which is `active`. The `completed` donation pool has no expenses against it at all. `mark`'s recruitment-fair claim is `confirmed` and would be the target if the pool status differed; pulling back a confirmed claim is a reversal, not a rejection, which the enum does not model.

**Field derivation.** Had a row matched, the write would have been
`status` → `rejected`. No row matched, so none applies.

**Visibility.** V6 — `charles` holds `reimbursement`, `expense-management` and `funding-sources`.

**Tables (4 → L3).** `reimbursement_requests` is the write target, `expenses` the allocation carrier, `funding_sources` the closed-pool test, `employees` the claimant.

## Verification SQL

```sql
-- resolves to zero rows; that is the answer
SELECT r.employee_username, r.title, r.status::text FROM reimbursement_requests r JOIN expenses x ON x.id=r.linked_expense_id CROSS JOIN LATERAL jsonb_array_elements(x.funding_allocation) alloc JOIN funding_sources f ON f.id=(alloc->>'funding_source_id')::uuid JOIN employees e ON e.username=r.employee_username WHERE f.status='completed';
```

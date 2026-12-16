---
id: post_l3_025
category: POST
difficulty: L3
tables: [reimbursement_requests, employees, expenses, funding_sources]
feature: expense_management
acting_user: quinn
visibility: V2
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Turn my pre-approved training claim into a company expense against the ITF grant.

## Expected API calls

1. `GET /reimbursement → own rows`
2. `GET /expense-management/expenses → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `expenses`.

**No row is created.** `expenses` holds 6 rows before the call and 6 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `title` | automated testing course | agent |
| `total_value` | `6800.00` | agent |
| `funding_allocation` | one element against the ITF grant | agent |
| `created_by` | `quinn` | server |

## Reasoning

**Resolution path.** The claim read may succeed under self-access; the expense create does not — `quinn` holds only `comment-thread`.

**Discriminators.** The training claim is `pre_approved`, not `paid` — the expense side of a claim is created when it settles, so this is premature as well as unauthorised. `quinn`'s other claim, the `approved` test-management add-on, is the near-miss by status but is software, not training. Charging a training course to the Innovation and Technology Fund would also misallocate a research grant, which an entitled caller should question.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V2 — a claimant does not create the company-side expense for their own claim.

**Tables (4 → L3).** `reimbursement_requests` and `employees` supply the claim, `expenses` is the protected write target, `funding_sources` the pool named.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.id::text, r.employee_username, r.title, r.status::text, r.estimated_amount::text FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username WHERE r.employee_username='quinn';

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 6
```

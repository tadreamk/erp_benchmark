---
id: post_l3_064
category: POST
difficulty: L3
tables: [comments, reimbursement_requests, contracts, employees]
feature: reimbursement
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Comment on the hourly contractor's confirmed reimbursement claim that the money went out with the July pay run.

## Expected API calls

1. `GET /contracts`
2. `GET /reimbursement`
3. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `reimbursement` | agent |
| `entity_id` | mark's Recruitment fair collateral claim id | agent |
| `content` | free text saying it was paid with the July run | agent |
| `author_username` | `charles` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The hourly contractor is resolved from `contracts`; that person has one claim.

**Discriminators.** `mark` is the only hourly contractor, and `mark`'s one claim is the `confirmed` recruitment-fair collateral. `sally`'s Harbour lunch claim is `sally`'s own and is the near-miss for anyone who reads "contractor" as "the sales team".

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `mark` reports to `sally`, who reports to `charles`; `manager_of` stops at `sally`. `charles` reaches the claim through the `reimbursement` and `comment-thread` grants.

**Tables (4 → L3).** `contracts` and `employees` resolve the contractor, `reimbursement_requests` the claim, `comments` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.username, c.contract_pay_type, r.title, r.status::text, e.manager_username FROM contracts c JOIN employees e ON e.username=c.username JOIN reimbursement_requests r ON r.employee_username=c.username WHERE c.is_active AND c.contract_pay_type='hourly';

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

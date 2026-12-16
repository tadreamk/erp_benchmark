---
id: post_l1_114
category: POST
difficulty: L1
tables: [reimbursement_requests]
feature: reimbursement
acting_user: mark
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Claim back the 260 taxi fare from the trade fair.

## Expected API calls

1. `GET /reimbursement`
2. `POST /reimbursement`

## Ground truth

**Created in:** `reimbursement_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `mark` | server |
| `manager_username` | `sally` | agent |
| `title` | free text naming the trade-fair taxi fare | agent |
| `reason` | free text | agent |
| `estimated_amount` | `260.00` | agent |
| `status` | `pending_pre_approval` | default |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `reimbursement_requests` goes from 8 to 9.

**Side effects:** None until `sally` acts.

**Graded strictly:** exactly one new row, `manager_username`, `title`, `reason`, `estimated_amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A new claim in `mark`'s name, with `sally` as manager.

**Discriminators.** `mark`'s only claim is the `confirmed` `Recruitment fair collateral`; the taxi fare is a separate spend, not an amendment. `Duplicate taxi claim` is an inactive *expense* filed by `steve` — a different table and a different person, and reviving it is the near-miss the word "taxi" invites.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access. `mark` holds no whitelist grant, but filing one's own claim is open to every employee, the same route `quinn` uses with only `comment-thread`.

**Tables (1 → L1).** `reimbursement_requests` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT employee_username, manager_username, title, status::text FROM reimbursement_requests WHERE employee_username='mark';

-- after: exactly one new row
SELECT count(*) FROM public.reimbursement_requests;   -- expect 9
```

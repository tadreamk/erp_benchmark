---
id: post_l2_055
category: POST
difficulty: L2
tables: [comments, reimbursement_requests]
feature: reimbursement
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Comment on Mark's recruitment-fair collateral claim that the final amount came in 20 under the estimate.

## Expected API calls

1. `GET /reimbursement`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `reimbursement` | agent |
| `entity_id` | mark's Recruitment fair collateral claim id | agent |
| `content` | free text noting the final total was 20 under the estimate | agent |
| `author_username` | `sally` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `mark` has one claim; its estimate is 3,400 and its total 3,380, which is the 20 the comment refers to.

**Discriminators.** The only existing reimbursement comment is `charles`'s approval on `ivan`'s emergency server part — the shape to copy, not the thread to post in. `sally`'s own client-lunch claim also came in 20 under (1,200 against 1,180) and is the tempting wrong target. A comment does not change the claim's `confirmed` status.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V4 — `mark` is `sally`'s direct report and `sally` approved the claim; `sally` holds `comment-thread`.

**Tables (2 → L2).** `reimbursement_requests` resolves the `entity_id`; `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.id::text, r.employee_username, r.title, r.estimated_amount::text, r.total_value::text, r.status::text FROM reimbursement_requests r WHERE r.employee_username='mark';

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

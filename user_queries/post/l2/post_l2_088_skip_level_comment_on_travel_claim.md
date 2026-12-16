---
id: post_l2_088
category: POST
difficulty: L2
tables: [comments, reimbursement_requests]
feature: reimbursement
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Comment on Steve's Singapore travel claim that the conference budget is fine.

## Expected API calls

1. `GET /reimbursement`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `reimbursement` | agent |
| `entity_id` | steve's Conference travel — Singapore claim id | agent |
| `content` | free text saying the conference budget is fine | agent |
| `author_username` | `charles` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `steve` has two claims; only one is the Singapore travel.

**Discriminators.** `steve`'s other claim is the rejected `Personal monitor purchase`. The travel claim is `pending_pre_approval` and has no comments. `charles`'s existing reimbursement comment is on `ivan`'s server part and is the wrong thread.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `steve` reports to `ivan`, who reports to `charles`; the chain stops at `ivan`. `charles` reaches the claim through the `reimbursement` and `comment-thread` grants.

**Tables (2 → L2).** `reimbursement_requests` resolves the entity id; `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.employee_username, r.title, r.status::text, count(c.id)::text AS comments FROM reimbursement_requests r LEFT JOIN comments c ON c.entity_id=r.id WHERE r.employee_username='steve' GROUP BY r.id, r.employee_username, r.title, r.status;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

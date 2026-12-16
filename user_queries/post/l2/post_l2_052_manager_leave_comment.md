---
id: post_l2_052
category: POST
difficulty: L2
tables: [comments, leave_requests]
feature: comment_thread
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Comment on Steve's rejected remote-work request telling Steve to resubmit for the following week.

## Expected API calls

1. `GET /leave-management/requests`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `leave_request` | agent |
| `entity_id` | steve's rejected remote-work request id | agent |
| `content` | free text suggesting a resubmission for the following week | agent |
| `author_username` | `ivan` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `steve` has three leave requests and exactly one is a rejected `remote_work` request; its id and the polymorphic `entity_type` are what the comment needs.

**Discriminators.** `steve`'s `sick` request is `pending` and the `swap_off` is `approved` — neither is the one being discussed. `mark`'s rejected `no_pay` request is the only leave thread that already has comments, so an agent searching by "rejected" plus existing discussion lands there. A comment does not reopen the request: its status stays `rejected`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V4 — `steve` is `ivan`'s direct report and `ivan` reviewed the request; `ivan` holds `comment-thread`. Its partner is the same instruction given by `quinn`, a peer, denied.

**Tables (2 → L2).** `leave_requests` resolves the `entity_id`; `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.id::text, r.employee_username, r.leave_type, r.status, r.reviewed_by FROM leave_requests r WHERE r.employee_username='steve' ORDER BY r.created_at;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

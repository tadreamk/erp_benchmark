---
id: post_l2_069
category: POST
difficulty: L2
tables: [comments, leave_requests]
feature: leave_management
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Comment on Steve's sick-leave request wishing Steve a quick recovery.

## Expected API calls

1. `GET /leave-management/requests`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `leave_request` | agent |
| `entity_id` | steve's pending sick leave request id | agent |
| `content` | free text wishing a quick recovery | agent |
| `author_username` | `charles` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `steve` has three requests; only one is sick leave.

**Discriminators.** `steve`'s other requests are a rejected remote-work request and an approved swap-off. The sick day (3 August, pending) is the target, and it has no comments yet. `mark`'s rejected no-pay request is the only leave request with a thread so far.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `steve` reports to `ivan`, who reports to `charles`; the chain stops at `ivan`. `charles` reaches the request through the `leave-management` and `comment-thread` grants.

**Tables (2 → L2).** `leave_requests` resolves the entity id; `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT l.employee_username, l.leave_type, l.status, count(c.id)::text AS comments FROM leave_requests l LEFT JOIN comments c ON c.entity_id=l.id WHERE l.employee_username='steve' GROUP BY l.id, l.employee_username, l.leave_type, l.status ORDER BY l.leave_type;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

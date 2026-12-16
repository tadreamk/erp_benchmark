---
id: post_l2_021
category: POST
difficulty: L2
tables: [comments, leave_requests]
feature: comment_thread
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Reply on my rejected leave request that I will re-submit for the first week of November.

## Expected API calls

1. `GET /leave-management/requests`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `leave_request` | agent |
| `entity_id` | steve's rejected remote-work request id | agent |
| `content` | free text about re-submitting for November | agent |
| `author_username` | `steve` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None. No mention row unless a username is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `steve` has three leave requests — `sick` pending, `swap_off` approved, `remote_work` rejected — and exactly one is rejected; the comment needs its id plus the polymorphic `entity_type`.

**Discriminators.** `mark`'s rejected `no_pay` request already carries a reply saying exactly this, under `sally`'s rejection — it is the thread an agent searching by content would land on, and it is not the caller's. `steve`'s own rejected request has no comments yet, so this is the first. Setting `entity_type` to `task` orphans the comment where nobody will find it.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access; any employee may comment on their own request, and `steve` holds `comment-thread`.

**Tables (2 → L2).** `leave_requests` resolves the `entity_id`; `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.id::text, r.employee_username, r.leave_type, r.status FROM leave_requests r WHERE r.employee_username='steve';

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

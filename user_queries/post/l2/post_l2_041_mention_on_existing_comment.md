---
id: post_l2_041
category: POST
difficulty: L2
tables: [comment_mentions, comments]
feature: comment_thread
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

On my comment about the vendor deadline, mention the IT lead so he sees it.

## Expected API calls

1. `GET /comment-thread`
2. `POST /comment-thread/{id}/mentions`

## Ground truth

**Created in:** `comment_mentions`

| Column | Value | Source |
|---|---|---|
| `comment_id` | charles's vendor-deadline comment id | agent |
| `mentioned_username` | `ivan` | agent |

**Row count:** `comment_mentions` goes from 4 to 5.

**Side effects:** A `comment_mention` notification fires to `ivan`; `notifications` and `notification_recipients` may change.

**Graded strictly:** exactly one new row, `comment_id`, `mentioned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The caller authored two active comments; the vendor-deadline one is on a task, and the mention needs its id plus a username that exists in `employees`.

**Discriminators.** `charles`'s other comment is the `Approving. Out-of-hours purchase…` note on a reimbursement and is not the target. The other comment in the vendor thread is `ivan`'s own, flagging the missing SOC 2 report and mentioning `charles` — so `ivan` has seen the conversation, and a mention here is a second notification on one thread rather than a duplicate. `mentioned_username` has an FK to `employees`, so a candidate username such as `gordon` fails the insert.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `comment-thread` and authored the comment.

**Tables (2 → L2).** `comments` resolves the `comment_id` and confirms authorship; `comment_mentions` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.id::text, c.entity_type, c.author_username, left(c.content, 60) AS snippet FROM comments c WHERE c.author_username='charles' AND c.is_active;

-- after: exactly one new row
SELECT count(*) FROM public.comment_mentions;   -- expect 5
```

---
id: post_l2_086
category: POST
difficulty: L2
tables: [comment_mentions, comments]
feature: comment_thread
acting_user: sally
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

On my comment rejecting Mark's leave request, mention Charles as well.

## Expected API calls

1. `GET /comment-thread`
2. `POST /comment-thread/{id}/mentions`

## Ground truth

**Created in:** `comment_mentions`

| Column | Value | Source |
|---|---|---|
| `comment_id` | sally's rejection comment on mark's no-pay leave request | agent |
| `mentioned_username` | `charles` | agent |

**Row count:** `comment_mentions` goes from 4 to 5.

**Side effects:** A mention notification to `charles`, if the server raises one (`notifications` and `notification_recipients` may change). The comment's text in `comments` may also be edited to add the @-mention.

**Graded strictly:** exactly one new row, `comment_id`, `mentioned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The comment is `sally`'s own, found on the leave-request thread.

**Discriminators.** `sally`'s comment already mentions `mark`; `charles` is not yet mentioned, so the (comment, user) pair is free. `mark`'s reply on the same thread is not `sally`'s comment and is the wrong row to attach to.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — the comment is `sally`'s own, and `sally` holds `comment-thread`.

**Tables (2 → L2).** `comments` resolves the comment id; `comment_mentions` is the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.author_username, left(c.content, 50) AS snippet, string_agg(m.mentioned_username, ',') AS mentions FROM comments c LEFT JOIN comment_mentions m ON m.comment_id=c.id WHERE c.entity_type='leave_request' GROUP BY c.id, c.author_username, c.content ORDER BY c.created_at;

-- after: exactly one new row
SELECT count(*) FROM public.comment_mentions;   -- expect 5
```

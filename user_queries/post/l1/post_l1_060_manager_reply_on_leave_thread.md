---
id: post_l1_060
category: POST
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: sally
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add a comment on Mark's rejected leave thread saying early November is fine to book.

## Expected API calls

1. `GET /comment-thread`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `leave_request` | agent |
| `entity_id` | mark's rejected no-pay request id | agent |
| `content` | free text confirming early November is fine | agent |
| `author_username` | `sally` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None unless someone is @-mentioned.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The thread exists: `sally`'s rejection and `mark`'s reply share one `entity_type` and `entity_id`, which the new comment reuses.

**Discriminators.** It is the only leave thread with comments. Editing `sally`'s own rejection comment to add the approval rewrites what was said at the time. A comment is not a decision: the request stays `rejected`, and the November dates need a new request from `mark`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V4 — `mark` is `sally`'s direct report and `sally` reviewed the request; `sally` holds `comment-thread`.

**Tables (1 → L1).** `comments` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT entity_type, entity_id::text, author_username, left(content, 60) AS snippet FROM comments WHERE entity_type='leave_request' ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

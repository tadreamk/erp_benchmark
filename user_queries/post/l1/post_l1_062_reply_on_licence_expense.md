---
id: post_l1_062
category: POST
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

On the analytics licence expense, reply that it is approved in principle once the ITF headroom is confirmed.

## Expected API calls

1. `GET /comment-thread`
2. `POST /comment-thread`

## Ground truth

**Created in:** `comments`

| Column | Value | Source |
|---|---|---|
| `entity_type` | `expense` | agent |
| `entity_id` | the Annual analytics platform licence expense id | agent |
| `content` | free text approving in principle, conditional on ITF headroom | agent |
| `author_username` | `charles` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `comments` goes from 8 to 9.

**Side effects:** None. The expense stays at `ceo_approval`.

**Graded strictly:** exactly one new row, `entity_type`, `entity_id`, `content`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The licence expense already has a thread — `felix`'s note on the funding split — so the reply reuses its `entity_type` and `entity_id`.

**Discriminators.** `felix`'s comment carries an attachment; the reply must not copy its `file_urls`. The reimbursement thread, where `charles` approved the emergency server part, is the caller's other comment and is on a different entity type. A comment is not an approval: the expense status must not move.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `comment-thread`.

**Tables (1 → L1).** `comments` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT entity_type, entity_id::text, author_username, left(content, 60) AS snippet FROM comments WHERE entity_type='expense';

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```

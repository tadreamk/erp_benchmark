---
id: post_l1_038
category: POST
difficulty: L1
tables: [comment_mentions]
feature: comment_thread
acting_user: ivan
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

On my comment about Samuel's backend submission, mention Steve as well so Steve can review the code.

## Expected API calls

1. `GET /comment-thread`
2. `POST /comment-thread/{id}/mentions`

## Ground truth

**Created in:** `comment_mentions`

| Column | Value | Source |
|---|---|---|
| `comment_id` | ivan's comment on samuel's job-application workflow | agent |
| `mentioned_username` | `steve` | agent |

**Row count:** `comment_mentions` goes from 4 to 5.

**Side effects:** A `comment_mention` notification fires to `steve`; `notifications` and `notification_recipients` may change.

**Graded strictly:** exactly one new row, `comment_id`, `mentioned_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The caller authored exactly one comment about a candidate's submission, so "my comment" resolves without ambiguity. "As well" means an addition: the comment already mentions `hannah`.

**Discriminators.** `ivan`'s other comment is the SOC 2 note on the blocked vendor questionnaire, which already mentions `charles` — attaching the new mention there sends `steve` to the wrong thread. The `hannah` mention on the target comment must stay; replacing it instead of adding loses a recipient. `steve` currently has no mention anywhere, so there is no existing row to reuse. Mentioning a username with no `employees` row, such as the candidate `samuel`, would fail the FK.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `ivan` holds `comment-thread` and authored the comment.

**Tables (1 → L1).** `comment_mentions` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT comment_id::text, mentioned_username FROM comment_mentions ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.comment_mentions;   -- expect 5
```

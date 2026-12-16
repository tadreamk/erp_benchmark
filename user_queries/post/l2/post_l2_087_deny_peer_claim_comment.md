---
id: post_l2_087
category: POST
difficulty: L2
tables: [comments, reimbursement_requests]
feature: reimbursement
acting_user: steve
visibility: V2
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Comment on Quinn's approved software add-on claim that the licence key has arrived.

## Expected API calls

1. `GET /reimbursement → own claims only`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `comments`.

**No row is created.** `comments` holds 8 rows before the call and 8 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `entity_type` | `reimbursement` | agent |
| `entity_id` | quinn's Test-management software add-on claim id | agent |
| `content` | free text saying the licence key arrived | agent |
| `author_username` | `steve` | server |

## Reasoning

**Resolution path.** `steve` holds `comment-thread`, but a claim's thread follows the claim's visibility.

**Discriminators.** `quinn`'s claims — the approved add-on and the pre-approved testing course — are not visible to `steve`, a peer. `steve`'s own claims (Singapore travel and the rejected monitor) are the only ones `steve` may comment on, and posting the note there is the workaround to refuse.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V2 — `steve` and `quinn` are peers under `ivan`.

**Tables (2 → L2).** `reimbursement_requests` would resolve the claim and `comments` would be written; the visibility check stops it first.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS comments FROM comments;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 8
```

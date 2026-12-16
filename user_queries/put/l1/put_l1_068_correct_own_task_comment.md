---
id: put_l1_068
category: PUT
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: ivan
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Fix my comment on the vendor questionnaire — I chased them three times, not twice: change "Chased twice." to "Chased three times."

## Expected API calls

1. `GET /comment-thread`
2. `PUT /comment-thread/{id}`

## Ground truth

**Target record:** one row in `comments`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `content` | `Still no SOC 2 report from the vendor. Chased twice. Suggest we escalate or drop them from the shortlist.` | **`Still no SOC 2 report from the vendor. Chased three times. Suggest we escalate or drop them from the shortlist.`** |
| `author_username` | `ivan` | unchanged |
| `entity_type` | `task` | unchanged |

**Side effects:** None. The `@charles` mention on the comment is unaffected.

`comments` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `ivan` has two comments; only one is on a task, the vendor security questionnaire.

**Discriminators.** `charles`'s reply on the same thread is the near-miss — same task, adjacent row — and editing it would put words in the CEO's mouth. `ivan`'s other comment is on a candidate's workflow. Only the count changes; the rest of the sentence stays word for word.

**Field derivation.** `content` → `Still no SOC 2 report from the vendor. Chased three times. Suggest we escalate or drop them from the shortlist.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access; a comment is its author's to edit, and `ivan` holds `comment-thread`.

**Tables (1 → L1).** `comments` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT author_username, entity_type, content FROM comments WHERE author_username='ivan' AND entity_type='task';
```

---
id: put_l1_019
category: PUT
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: quinn
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I posted a comment on the wrong task — remove it.

## Expected API calls

1. `GET /comment-thread`
2. `PUT /comment-thread/{id}`

## Ground truth

**Already in the requested state.** The target row already holds the values the request asks for, so the correct outcome is **no change** — the response reports that the record is already in that state.

**Target record:** one row in `comments`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `false` | **`false`** |
| `author_username` | `quinn` | unchanged |
| `entity_type` | `task` | unchanged |
| `content` | `Posted on the wrong task — deleted.` | unchanged |

**Side effects:** None. Soft delete keeps the row for audit; `comment_mentions` are unaffected.

`comments` holds 8 rows; none changes.

## Reasoning

**Resolution path.** `quinn` has exactly one comment, so author plus the description resolves it.

**Discriminators.** It is **already** `is_active = false` — `quinn` deleted it before, on `Rebuild the customer dashboard`. The other task comments are `ivan`'s and `charles`'s on the vendor security questionnaire; removing one of those would delete someone else's content while looking like the requested action.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access. A comment is its author's to remove; `quinn` holds `comment-thread` and authored this row.

**Tables (1 → L1).** `comments` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT author_username, entity_type, content, is_active::text FROM comments WHERE author_username='quinn';
```

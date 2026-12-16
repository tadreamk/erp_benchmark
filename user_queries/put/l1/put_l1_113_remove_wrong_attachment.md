---
id: put_l1_113
category: PUT
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: felix
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I attached the wrong spreadsheet to my comment on the analytics licence — take the attachment off.

## Expected API calls

1. `GET /comment-thread`
2. `PUT /comment-thread/{id}`

## Ground truth

**Target record:** one row in `comments`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `file_urls` | `["https://storage.synthetic.invalid/comments/analytics-licence-split.xlsx"]` | **`[]`** |
| `author_username` | `felix` | unchanged |
| `entity_type` | `expense` | unchanged |

**Side effects:** None.

`comments` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `felix` has one comment, on the analytics licence expense, with one file attached.

**Discriminators.** It is the only comment in the dataset with an attachment; `ivan`'s and `charles`'s comments on the vendor questionnaire have none. The comment text still says "Allocation sheet attached" — the request is only about the file, so the text stays as written. The comment itself must not be deleted.

**Field derivation.** `file_urls` → `[]`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a comment is its author's to edit, and `felix` holds `comment-thread`.

**Tables (1 → L1).** `comments` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT author_username, entity_type, file_urls::text FROM comments WHERE author_username='felix';
```

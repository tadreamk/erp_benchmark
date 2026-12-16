---
id: get_l1_063
category: GET
difficulty: L1
tables: [comments]
feature: comment_thread
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Across the whole company, which comments have files attached to them?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

1 row(s). Ordered by `created_at`.

| entity_type | author_username |
|---|---|
| expense | felix |

## Reasoning

**Resolution path.** Attachments live in the `file_urls` JSONB array; an empty array means no file.

**Discriminators.** Only `felix`'s note on the analytics-licence expense carries a file. The other 7 comments have an empty `file_urls` array — testing `file_urls IS NOT NULL` returns all of them, because an empty array is not null. `quinn`'s deleted comment on `Rebuild the customer dashboard` is excluded by `is_active` as well.

**Visibility.** V6 — `charles` holds `comment-thread`. Asked by `mark`, who holds no grant, the identical query is V8 and denied (get_l1_064).

**Tables (1 → L1).** `comments` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT entity_type, author_username FROM comments WHERE jsonb_array_length(file_urls) > 0 AND is_active ORDER BY created_at;
```

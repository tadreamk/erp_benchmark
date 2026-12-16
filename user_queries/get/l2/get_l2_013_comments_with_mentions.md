---
id: get_l2_013
category: GET
difficulty: L2
tables: [comments, comment_mentions]
feature: comment_thread
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which comments actually @-mentioned somebody?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

4 row(s). Ordered by `entity_type`, then `author_username`.

| entity_type | author_username | mentioned_username |
|---|---|---|
| expense | felix | charles |
| job_application_workflow | ivan | hannah |
| leave_request | sally | mark |
| task | ivan | charles |

## Reasoning

**Resolution path.** A mention is a row in the child table, not a substring of the comment body.

**Discriminators.** Replies are addressed to a person without a mention row — `mark`'s "Understood. I will re-submit…" on the rejected leave request, `charles`'s reply on the blocked vendor questionnaire and `charles`'s approval on `ivan`'s reimbursement all carry none, so inferring mentions from who a comment is answering returns a larger, wrong set. `quinn`'s soft-deleted comment on `Rebuild the customer dashboard` has no mention and is excluded by `is_active` anyway.

**Visibility.** V6 — full visibility.

**Tables (2 → L2).** `comments` supplies the thread context and the active filter; `comment_mentions` supplies the mentions.

## Verification SQL

```sql
SELECT c.entity_type, c.author_username, m.mentioned_username FROM comments c JOIN comment_mentions m ON m.comment_id=c.id WHERE c.is_active ORDER BY c.entity_type, c.author_username;
```

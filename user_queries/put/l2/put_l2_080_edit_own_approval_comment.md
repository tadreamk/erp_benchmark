---
id: put_l2_080
category: PUT
difficulty: L2
tables: [comments, reimbursement_requests]
feature: comment_thread
acting_user: charles
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

My comment approving the emergency server part should say it was approved under the emergency purchase policy — change its opening "Approving." to "Approving under the emergency purchase policy."

## Expected API calls

1. `GET /reimbursement`
2. `GET /comment-thread`
3. `PUT /comment-thread/{id}`

## Ground truth

**Target record:** one row in `comments`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `content` | `Approving. Out-of-hours purchase was the right call — the build pipeline was down.` | **`Approving under the emergency purchase policy. Out-of-hours purchase was the right call — the build pipeline was down.`** |
| `author_username` | `charles` | unchanged |
| `title` | `Emergency server part` | unchanged |

**Side effects:** None.

`comments` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `charles` has one comment on a reimbursement, `ivan`'s emergency server part.

**Discriminators.** `charles`'s other comment is on the vendor questionnaire task. The claim itself is still `pending_ceo`; editing the comment does not approve it.

**Field derivation.** `content` → `Approving under the emergency purchase policy. Out-of-hours purchase was the right call — the build pipeline was down.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a comment is its author's to edit.

**Tables (2 → L2).** `reimbursement_requests` confirms the claim; `comments` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT c.author_username, c.content, r.title FROM comments c JOIN reimbursement_requests r ON r.id=c.entity_id WHERE c.author_username='charles' AND c.entity_type='reimbursement';
```

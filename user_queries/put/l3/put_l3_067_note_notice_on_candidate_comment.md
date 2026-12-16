---
id: put_l3_067
category: PUT
difficulty: L3
tables: [comments, comment_mentions, job_application_workflows, job_applications]
feature: comment_thread
acting_user: ivan
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

On my comment about the backend candidate where I tagged Hannah, add the sentence "Notice period is one month." at the end.

## Expected API calls

1. `GET /job-applications`
2. `GET /comment-thread`
3. `PUT /comment-thread/{id}`

## Ground truth

**Target record:** one row in `comments`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `content` | `Strongest submission we have had for this post. Worth moving quickly — he is interviewing elsewhere.` | **`Strongest submission we have had for this post. Worth moving quickly — he is interviewing elsewhere. Notice period is one month.`** |
| `author_username` | `ivan` | unchanged |
| `mentioned_username` | `hannah` | unchanged |
| `candidate` | `samuel` | unchanged |

**Side effects:** None. The mention of `hannah` is unchanged.

`comments` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** `ivan` has two comments; the one that tags `hannah` is on `samuel`'s application.

**Discriminators.** `ivan`'s other comment, on the vendor questionnaire, tags `charles`. The sentence is appended; the existing text stays word for word.

**Field derivation.** `content` → `Strongest submission we have had for this post. Worth moving quickly — he is interviewing elsewhere. Notice period is one month.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — a comment is its author's to edit, and `ivan` holds `comment-thread`.

**Tables (4 → L3).** `comment_mentions` finds the tagged comment, `job_application_workflows` and `job_applications` the candidate, and `comments` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT c.author_username, c.content, m.mentioned_username, w.username AS candidate FROM comments c JOIN comment_mentions m ON m.comment_id=c.id JOIN job_application_workflows w ON w.id=c.entity_id JOIN job_applications a ON w.job_application_ids ? a.id::text WHERE c.author_username='ivan' AND m.mentioned_username='hannah';
```

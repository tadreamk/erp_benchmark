---
id: get_l2_067
category: GET
difficulty: L2
tables: [comments, job_application_workflows]
feature: comment_thread
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What has been said in the comment threads on candidates?

## Expected API calls

1. `GET /job-applications/workflows`
2. `GET /comment-thread`

## Ground truth

1 row(s). Single row.

| candidate | content |
|---|---|
| samuel | Strongest submission we have had for this post. Worth moving quickly — he is interviewing elsewhere. |

## Reasoning

**Resolution path.** Candidate threads hang off `job_application_workflow` rows.

**Discriminators.** One comment: `ivan` on `samuel`'s workflow. `candy`'s interview and `doris`'s hire generated notifications, not comments — notifications are a separate table and must not be read as discussion.

**Visibility.** V6 — `hannah` holds `job-applications` and `comment-thread`.

**Tables (2 → L2).** `comments` holds the text; `job_application_workflows` names the candidate and stage.

## Verification SQL

```sql
SELECT w.username AS candidate, c.content FROM comments c JOIN job_application_workflows w ON w.id=c.entity_id WHERE c.entity_type='job_application_workflow' AND c.is_active;
```

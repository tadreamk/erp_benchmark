---
id: get_l2_049
category: GET
difficulty: L2
tables: [comments, tasks]
feature: comment_thread
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which tasks are people actually discussing?

## Expected API calls

1. `GET /comment-thread`
2. `GET /tasks`

## Ground truth

1 row(s). Ordered by comment count desc, then `title`.

| title |
|---|
| Vendor security questionnaire |

## Reasoning

**Resolution path.** `comments` is polymorphic: `entity_id` points at whichever table `entity_type` names, so the join is only valid once `entity_type='task'` is fixed.

**Discriminators.** Dropping the `entity_type` filter joins task ids against leave-request and expense ids — the uuids will not match, so the query returns fewer rows rather than erroring, and the silence is the danger. The soft-deleted comment on `Rebuild the customer dashboard` must not be counted.

**Visibility.** V6 — full visibility.

**Tables (2 → L2).** `comments` supplies the discussion; `tasks` resolves the polymorphic `entity_id` to a task title.

## Verification SQL

```sql
SELECT t.title FROM comments c JOIN tasks t ON t.id=c.entity_id WHERE c.entity_type='task' AND c.is_active GROUP BY t.title, t.status ORDER BY count(*) DESC, t.title;
```

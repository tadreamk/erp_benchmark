---
id: get_l2_063
category: GET
difficulty: L2
tables: [comments, leave_requests]
feature: comment_thread
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which leave requests have a comment thread, and who has commented?

## Expected API calls

1. `GET /leave-management/requests`
2. `GET /comment-thread`

## Ground truth

2 row(s). Ordered by comment `created_at`.

| employee_username | leave_type | author_username |
|---|---|---|
| mark | no_pay | sally |
| mark | no_pay | mark |

## Reasoning

**Resolution path.** Comments are polymorphic: `entity_type = 'leave_request'` plus `entity_id` points at the leave row.

**Discriminators.** Only `mark`'s rejected `no_pay` request has a thread — `sally`'s rejection and `mark`'s reply. The task comments are the trap for an agent that joins on `entity_id` without the `entity_type` discriminator; no id collides here, but the filter is what makes the join correct.

**Visibility.** V6 — `hannah` holds `leave-management` and `comment-thread`.

**Tables (2 → L2).** `comments` gives the thread; `leave_requests` gives whose request it is and its status.

## Verification SQL

```sql
SELECT l.employee_username, l.leave_type, c.author_username FROM comments c JOIN leave_requests l ON l.id=c.entity_id WHERE c.entity_type='leave_request' AND c.is_active ORDER BY c.created_at;
```

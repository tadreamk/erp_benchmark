---
id: get_l2_065
category: GET
difficulty: L2
tables: [comments, reimbursement_requests]
feature: reimbursement
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Has anyone commented on my team's reimbursement claims?

## Expected API calls

1. `GET /reimbursement`
2. `GET /comment-thread`

## Ground truth

0 row(s). No rows expected.

_0 rows._

## Reasoning

**Resolution path.** "My team's claims" are claims whose `manager_username` is the caller; then look for comments on them.

**Discriminators.** The only reimbursement comment is `charles`'s note on `ivan`'s **own** emergency server part, whose manager is `charles`. It is about `ivan`, not his team, so the correct answer is **empty**. Returning it confuses "my claim" with "my team's claim".

**Visibility.** V4 — downward visibility over `steve`'s and `quinn`'s claims, which `ivan` approves.

**Tables (2 → L2).** `reimbursement_requests` defines the team's claims; `comments` holds the threads.

## Verification SQL

```sql
SELECT r.employee_username, r.title, c.author_username FROM comments c JOIN reimbursement_requests r ON r.id=c.entity_id WHERE c.entity_type='reimbursement' AND c.is_active AND r.manager_username='ivan';
```

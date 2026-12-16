---
id: get_l1_004
category: GET
difficulty: L1
tables: [tasks]
feature: task_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Across the whole company, what work is currently blocked?

## Expected API calls

1. `GET /tasks`

## Ground truth

1 row(s). Ordered by `title`.

| title |
|---|
| Vendor security questionnaire |

## Reasoning

**Resolution path.** "Blocked" is a `task_status` member, not a figure of speech — it maps to `status='blocked'` and needs no interpretation beyond that.

**Discriminators.** The other 15 tasks span the six remaining statuses. The nearest misses are the `request_approval` rows, which are also *waiting on someone*, and the `in_queue` rows, which are also *not being worked on* — neither is blocked. An agent that reads "blocked" loosely returns four rows instead of 1.

**Visibility.** V6 — `charles` holds every grant, so the whole task table is visible. Asked by `quinn` (whose only grant is `comment-thread`, not `task-projects`) the correct outcome is `denied`.

**Tables (1 → L1).** `tasks` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM tasks WHERE status='blocked' ORDER BY title;
```

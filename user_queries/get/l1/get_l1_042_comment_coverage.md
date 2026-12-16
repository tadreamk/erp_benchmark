---
id: get_l1_042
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

Which parts of the system are people actually commenting on?

## Expected API calls

1. `GET /comment-thread`

## Ground truth

5 row(s). Ordered by comment count desc, then `entity_type`.

| entity_type | comments |
|---|---|
| leave_request | 2 |
| task | 2 |
| expense | 1 |
| job_application_workflow | 1 |
| reimbursement | 1 |

## Reasoning

**Resolution path.** A group-by on `entity_type`, restricted to active comments.

**Discriminators.** One comment is `is_active = false` — posted on the wrong task and deleted. Including it inflates the `task` bucket by one and is invisible unless the flag is checked.

**Visibility.** V6 — full visibility.

**Tables (1 → L1).** `comments` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT entity_type, count(*)::text AS comments FROM comments WHERE is_active GROUP BY entity_type ORDER BY count(*) DESC, entity_type;
```

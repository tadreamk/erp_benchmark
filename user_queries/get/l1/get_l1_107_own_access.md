---
id: get_l1_107
category: GET
difficulty: L1
tables: [user_whitelist]
feature: whitelist
acting_user: quinn
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which parts of the system am I allowed into?

## Expected API calls

1. `GET /whitelist (scoped to the caller)`

## Ground truth

1 row(s). Ordered by `erp_endpoint`.

| erp_endpoint |
|---|
| comment-thread |

## Reasoning

**Resolution path.** The caller's own active grant rows.

**Discriminators.** `quinn` holds a single grant, `comment-thread`. `steve` holds the same single grant and is the easy wrong row. `quinn` runs a task and scored candidates, but neither gives her a route.

**Visibility.** V1 — self-access.

**Tables (1 → L1).** `user_whitelist` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT erp_endpoint FROM user_whitelist WHERE username='quinn' AND is_active ORDER BY erp_endpoint;
```

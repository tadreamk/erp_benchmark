---
id: put_l1_065
category: PUT
difficulty: L1
tables: [user_whitelist]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Steve no longer needs the comment-thread access — switch that grant off.

## Expected API calls

1. `GET /whitelist`
2. `PUT /whitelist/{id}`

## Ground truth

**Target record:** one row in `user_whitelist`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `username` | `steve` | unchanged |
| `erp_endpoint` | `comment-thread` | unchanged |

**Side effects:** None. `steve`'s existing comments stay; only new comment-thread calls are refused.

`user_whitelist` holds 45 rows; exactly one changes.

## Reasoning

**Resolution path.** The username plus the endpoint resolves one grant; grants are deactivated, not deleted.

**Discriminators.** Five other people hold `comment-thread`, including `quinn`, whose grant is the near-miss — same team, same endpoint. `steve` holds no other grant, so after this write `steve` has none; that is the stated intent, not a side effect to avoid.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `whitelist`, the only holder in this org.

**Tables (1 → L1).** `user_whitelist` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username='steve' AND erp_endpoint='comment-thread';
```

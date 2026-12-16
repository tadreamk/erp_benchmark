---
id: put_l1_118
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

Ivan has stopped using the librarian — switch off Ivan's librarian access.

## Expected API calls

1. `GET /whitelist`
2. `PUT /whitelist/{id}`

## Ground truth

**Target record:** one row in `user_whitelist`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `username` | `ivan` | unchanged |
| `erp_endpoint` | `librarian` | unchanged |

**Side effects:** None.

`user_whitelist` holds 45 rows; exactly one changes.

## Reasoning

**Resolution path.** Two users hold `librarian`; the request names `ivan`.

**Discriminators.** `charles`'s own `librarian` grant is the other row — switching it off cuts the caller's access while reporting success. `ivan`'s `equipment-management` and `comment-thread` grants stay on.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (1 → L1).** `user_whitelist` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username='ivan' AND erp_endpoint='librarian';
```

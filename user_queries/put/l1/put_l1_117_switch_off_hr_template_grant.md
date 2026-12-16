---
id: put_l1_117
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

Hannah has handed document templates over to Finance — switch off Hannah's templates access.

## Expected API calls

1. `GET /whitelist`
2. `PUT /whitelist/{id}`

## Ground truth

**Target record:** one row in `user_whitelist`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `username` | `hannah` | unchanged |
| `erp_endpoint` | `document-templates` | unchanged |

**Side effects:** None. `hannah` keeps the other eight grants.

`user_whitelist` holds 45 rows; exactly one changes.

## Reasoning

**Resolution path.** `hannah` holds nine grants; one is `document-templates`.

**Discriminators.** `charles`'s own `document-templates` grant is the other row for that endpoint and must stay on. The request does not ask for a grant to be given to Finance, so nothing is created for `felix`.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (1 → L1).** `user_whitelist` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username='hannah' AND erp_endpoint='document-templates';
```

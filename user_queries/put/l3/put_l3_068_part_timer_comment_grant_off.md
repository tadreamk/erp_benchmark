---
id: put_l3_068
category: PUT
difficulty: L3
tables: [user_whitelist, company_roles, employees, contracts]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The part-time employee with no company role does not need comment access any more — switch it off.

## Expected API calls

1. `GET /contracts`
2. `GET /company-roles`
3. `GET /whitelist`
4. `PUT /whitelist/{id}`

## Ground truth

**Target record:** one row in `user_whitelist`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `is_active` | `true` | **`false`** |
| `username` | `quinn` | unchanged |
| `erp_endpoint` | `comment-thread` | unchanged |

**Side effects:** None. `quinn` is left with no grants.

`user_whitelist` holds 45 rows; exactly one changes.

## Reasoning

**Resolution path.** The only active part-time contract is `quinn`'s; `quinn` holds no role and one grant, `comment-thread`.

**Discriminators.** `steve` also holds only `comment-thread` but is full-time. `mark` is not full-time either, but is a contractor and holds no grants at all.

**Field derivation.** `is_active` → `false`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (4 → L3).** `contracts` gives the employment type, `employees` and `company_roles` confirm no role, and `user_whitelist` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT w.username, w.erp_endpoint, w.is_active::text FROM user_whitelist w JOIN employees e ON e.username=w.username JOIN contracts k ON k.username=e.username AND k.is_active LEFT JOIN company_roles r ON r.username=e.username AND r.is_active WHERE k.employment_type='Part-time' AND r.id IS NULL AND w.erp_endpoint='comment-thread';
```

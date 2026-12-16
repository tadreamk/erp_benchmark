---
id: post_l2_085
category: POST
difficulty: L2
tables: [user_whitelist, company_roles]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give the head of IT the employees grant so IT can set up accounts for new starters.

## Expected API calls

1. `GET /company-roles`
2. `GET /whitelist`
3. `POST /whitelist`

## Ground truth

**Created in:** `user_whitelist`

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `employees` | agent |
| `username` | `ivan` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `user_whitelist` goes from 45 to 46.

**Side effects:** None. The grant takes effect on `ivan`'s next request.

**Graded strictly:** exactly one new row, `erp_endpoint`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `head_of_it` is resolved from `company_roles`, then the grant list is checked.

**Discriminators.** `head_of_it` is `ivan`, whose grants are `comment-thread`, `equipment-management` and `librarian`; `employees` is not among them. `hannah` and `charles` hold `employees` and show the key spelling.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (2 → L2).** `company_roles` resolves the person; `user_whitelist` is the duplicate check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.role_title, r.username, string_agg(w.erp_endpoint, ',' ORDER BY w.erp_endpoint) AS grants FROM company_roles r JOIN user_whitelist w ON w.username=r.username AND w.is_active WHERE r.is_active GROUP BY r.role_title, r.username ORDER BY r.role_title;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 46
```

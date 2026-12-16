---
id: post_l2_059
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

Give the head of finance the contracts grant so payroll can check salary terms directly.

## Expected API calls

1. `GET /company-roles`
2. `GET /whitelist`
3. `POST /whitelist`

## Ground truth

**Created in:** `user_whitelist`

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `contracts` | agent |
| `username` | `felix` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `user_whitelist` goes from 45 to 46.

**Side effects:** None. The grant takes effect on `felix`'s next request.

**Graded strictly:** exactly one new row, `erp_endpoint`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The role resolves the person: `head_of_finance` is `felix`, who holds seven grants and not `contracts`.

**Discriminators.** `hannah` holds `contracts` as `head_of_hr` and is the row to copy the key from, not the subject. `payslip` is already `felix`'s and is the near-miss for "payroll". Granting `personal-particulars` as well goes beyond salary terms.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `whitelist` and `company-roles`.

**Tables (2 → L2).** `company_roles` resolves the head of finance; `user_whitelist` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT cr.role_title, cr.username, string_agg(w.erp_endpoint, ',' ORDER BY w.erp_endpoint) AS grants FROM company_roles cr LEFT JOIN user_whitelist w ON w.username=cr.username AND w.is_active WHERE cr.is_active GROUP BY cr.role_title, cr.username ORDER BY cr.role_title;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 46
```

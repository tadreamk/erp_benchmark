---
id: post_l2_036
category: POST
difficulty: L2
tables: [user_whitelist, employees]
feature: whitelist
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give whoever currently has no access at all the comment-thread grant, so they can at least join discussions.

## Expected API calls

1. `GET /employees`
2. `GET /whitelist`
3. `POST /whitelist`

## Ground truth

**Created in:** `user_whitelist`

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `comment-thread` | agent |
| `username` | `mark` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `user_whitelist` goes from 45 to 46.

**Side effects:** None. The grant takes effect on `mark`'s next request.

**Graded strictly:** exactly one new row, `erp_endpoint`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** An anti-join across the active roster finds the one person with no active grant.

**Discriminators.** `quinn` and `steve` each hold exactly one grant — `comment-thread` — and are the nearest misses for "barely any access"; a threshold-based reading returns them too and would create duplicate grants they already have. `erp_endpoint` must be an `ErpEndpointEnum` member; a plausible-looking invented key creates a grant that gates nothing.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `mark` reports to `sally`, two levels below the CEO, so `mark` is not in `charles`'s `manager_of` set (`hannah`, `felix`, `sally`, `ivan`); the chain alone (manager_of is one level) would not reach the subject. The access comes from `charles`'s `whitelist` grant, which no chain would confer. `sally`, the actual manager, cannot grant access at all.

**Tables (2 → L2).** `employees` supplies the roster and the anti-join; `user_whitelist` is the write target. The reporting line is read and deliberately not relied on.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, e.preferred_name FROM employees e WHERE e.is_active AND NOT EXISTS (SELECT 1 FROM user_whitelist w WHERE w.username=e.username AND w.is_active);

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 46
```

---
id: post_l1_047
category: POST
difficulty: L1
tables: [user_whitelist]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give Mark access to customer management — Mark needs to log the leads from the trade fair.

## Expected API calls

1. `GET /whitelist`
2. `POST /whitelist`

## Ground truth

**Created in:** `user_whitelist`

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `customer-management` | agent |
| `username` | `mark` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `user_whitelist` goes from 45 to 46.

**Side effects:** None. The grant takes effect immediately on the next request `mark` makes.

**Graded strictly:** exactly one new row, `erp_endpoint`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The endpoint key must be an `ErpEndpointEnum` member — the GET shows the exact spelling used in existing grants.

**Discriminators.** `mark` holds **zero** grants, so the GET returns nothing for that username; that emptiness is the state being fixed, not an error. `sally`'s `customer-management` row shows the exact key spelling — "customers" or "crm" would produce a grant that gates nothing. `sally`'s `comment-thread` row is the near-miss that must not be copied across. `quinn` holds only `comment-thread` and shows what a minimal grant set looks like.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `whitelist`, the endpoint governing all the others.

**Tables (1 → L1).** `user_whitelist` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username IN ('mark','quinn','sally') ORDER BY username, erp_endpoint;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 46
```

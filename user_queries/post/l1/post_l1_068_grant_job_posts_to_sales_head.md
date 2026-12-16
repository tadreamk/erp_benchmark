---
id: post_l1_068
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

Give Sally the job-posts grant so Sally can draft marketing roles directly.

## Expected API calls

1. `GET /whitelist`
2. `POST /whitelist`

## Ground truth

**Created in:** `user_whitelist`

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `job-posts` | agent |
| `username` | `sally` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `user_whitelist` goes from 45 to 46.

**Side effects:** None.

**Graded strictly:** exactly one new row, `erp_endpoint`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The endpoint and the person are named.

**Discriminators.** `job-posts` is held by `charles` and `hannah`; `sally` holds `customer-management` and `comment-thread`. `job-applications` is the neighbouring recruitment grant and must not be added as well — the query asks for drafting posts, not reading applicants.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (1 → L1).** `user_whitelist` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT username, erp_endpoint FROM user_whitelist WHERE erp_endpoint='job-posts' OR username='sally' ORDER BY username, erp_endpoint;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 46
```

---
id: post_l1_132
category: POST
difficulty: L1
tables: [user_whitelist]
feature: whitelist
acting_user: hannah
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Grant Quinn the job-applications access so Quinn can screen the QA candidates.

## Expected API calls

1. `GET /whitelist → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `user_whitelist`.

**No row is created.** `user_whitelist` holds 45 rows before the call and 45 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `job-applications` | agent |
| `username` | `quinn` | agent |
| `created_by` | `hannah` | server |

## Reasoning

**Resolution path.** Grants are handed out through the `whitelist` route.

**Discriminators.** `hannah` holds `job-applications` but not `whitelist`; holding a grant is not the same as being able to give it away. `quinn`'s only grant, `comment-thread`, must not be revealed in the refusal.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 — `hannah` heads HR and recruitment but holds no `whitelist` grant; that is `charles`'s alone.

**Tables (1 → L1).** `user_whitelist` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS grants FROM user_whitelist;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 45
```

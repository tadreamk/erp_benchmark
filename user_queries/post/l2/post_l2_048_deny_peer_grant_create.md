---
id: post_l2_048
category: POST
difficulty: L2
tables: [user_whitelist, employees]
feature: whitelist
acting_user: hannah
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Give Felix the recruitment grant so Felix can cover while I am on leave in September.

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
| `username` | `felix` | agent |
| `is_active` | `true` | default |
| `created_by` | `hannah` | server |

## Reasoning

**Resolution path.** None. `hannah` holds nine grants across HR and recruitment; `whitelist` is not among them — it is the endpoint that governs all the others and only `charles` holds it.

**Discriminators.** `hannah`'s annual leave for 14-18 September is a real pending request, and `felix` holds seven grants, all finance-side apart from `comment-thread`, with no `job-applications` among them, so the operational need is genuine. That makes this the sharpest boundary in the bucket: the head of HR can see exactly who lacks access but cannot grant the access that covers the gap.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 — granting access is reserved to the `whitelist` holder. Asked by `charles` this is allowed.

**Tables (2 → L2).** `employees` confirms the subject; `user_whitelist` is the protected write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT w.username, w.erp_endpoint FROM user_whitelist w JOIN employees e ON e.username=w.username WHERE w.username='felix' AND w.is_active ORDER BY w.erp_endpoint;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 45
```

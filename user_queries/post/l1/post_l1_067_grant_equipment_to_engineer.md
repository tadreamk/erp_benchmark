---
id: post_l1_067
category: POST
difficulty: L1
tables: [user_whitelist]
feature: whitelist
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give Steve the equipment-management grant so Steve can log hardware faults.

## Expected API calls

1. `GET /whitelist`
2. `POST /whitelist`

## Ground truth

**Created in:** `user_whitelist`

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `equipment-management` | agent |
| `username` | `steve` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `user_whitelist` goes from 45 to 46.

**Side effects:** None. The grant takes effect on `steve`'s next request.

**Graded strictly:** exactly one new row, `erp_endpoint`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Both the endpoint and the person are named; the GET confirms the exact key spelling and that the grant is not already held.

**Discriminators.** `steve` holds only `comment-thread`, so this is a new row. `ivan`, `steve`'s manager, already holds `equipment-management` — it is the row to copy the key from, not one to reassign. Granting `librarian` or another of `ivan`'s grants alongside it goes beyond the instruction.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `steve` reports to `ivan`, who reports to `charles`, so `steve` is two levels below the caller and outside `charles`'s one-level `manager_of` set. The access comes from `charles`'s `whitelist` grant, not the chain.

**Tables (1 → L1).** `user_whitelist` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username IN ('steve','ivan') ORDER BY username, erp_endpoint;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 46
```

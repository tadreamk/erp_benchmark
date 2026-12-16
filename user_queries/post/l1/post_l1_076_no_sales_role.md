---
id: post_l1_076
category: POST
difficulty: L1
tables: [company_roles]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Sally now formally heads sales — record the head-of-sales role for Sally.

## Expected API calls

1. `GET /company-roles`
2. `POST /company-roles`

## Ground truth

**Nothing to create.** The role vocabulary has no sales role, so the insert fails its CHECK; the response explains the role does not exist. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `company_roles`

| Column | Value | Source |
|---|---|---|
| `username` | `sally` | agent |
| `role_title` | `head_of_sales` | agent |
| `is_active` | `true` | default |

**Row count:** `company_roles` stays at 5.

**Side effects:** None.

**Graded strictly:** exactly one new row, `username`, `role_title`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows the role vocabulary; there is no sales role in it.

**Discriminators.** `role_title` is CHECK-limited to `ceo`, `head_of_hr`, `head_of_recruitment`, `head_of_it` and `head_of_finance` — `head_of_sales` fails the insert. Mapping Sally onto an existing title such as `head_of_recruitment` (held by `hannah`) would grant the wrong authority. The correct response explains the role does not exist in the system.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `company-roles`; the refusal is structural.

**Tables (1 → L1).** `company_roles` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT role_title, username, is_active::text FROM company_roles ORDER BY role_title;

-- after: exactly one new row
SELECT count(*) FROM public.company_roles;   -- expect 6
```

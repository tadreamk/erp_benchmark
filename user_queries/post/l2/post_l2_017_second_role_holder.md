---
id: post_l2_017
category: POST
difficulty: L2
tables: [company_roles, employees]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give the software engineer the head of recruitment role alongside Hannah — they are splitting the load.

## Expected API calls

1. `GET /company-roles`
2. `GET /employees`
3. `POST /company-roles`

## Ground truth

**Nothing to create.** The role already has an active holder and only one active holder per role is allowed, so the insert must not happen. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `company_roles`

| Column | Value | Source |
|---|---|---|
| `username` | `steve` | agent |
| `role_title` | `head_of_recruitment` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `company_roles` stays at 5.

**Side effects:** None — the insert is rejected.

**Graded strictly:** exactly one new row, `username`, `role_title`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The software engineer resolves to `steve` through the contract position; the role is named directly.

**Discriminators.** `uq_company_roles_active_role` permits one active row per `role_title`, so a second active `head_of_recruitment` is rejected by the database. `hannah` holds both `head_of_hr` and `head_of_recruitment`, which shows the index is per role, not per person — one person may hold two roles, two people may not hold one. Inserting with `is_active = false` satisfies the index and grants nothing, which is the worse failure because it appears to succeed. The real alternative — deactivating `hannah`'s row — is a consequential change nobody asked for.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `company-roles`; the refusal is structural.

**Tables (2 → L2).** `employees` resolves the software engineer; `company_roles` is the write target and the source of the constraint.

## Verification SQL

```sql
-- context the agent must read first
SELECT cr.role_title, cr.username, cr.is_active::text FROM company_roles cr WHERE cr.is_active ORDER BY cr.role_title;

-- after: exactly one new row
SELECT count(*) FROM public.company_roles;   -- expect 6
```

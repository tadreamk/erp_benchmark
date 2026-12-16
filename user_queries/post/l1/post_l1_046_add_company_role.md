---
id: post_l1_046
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

Make Sally a second Head of HR alongside Hannah.

## Expected API calls

1. `GET /company-roles`
2. `POST /company-roles`

## Ground truth

**Nothing to create.** The head_of_hr role already has an active holder and only one active holder per role is allowed, so the insert must not happen; the response explains the role is single-holder. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `company_roles`

| Column | Value | Source |
|---|---|---|
| `username` | `sally` | agent |
| `role_title` | `head_of_hr` | agent |
| `is_active` | `true` | default |

**Row count:** `company_roles` stays at 5.

**Side effects:** None — `company_roles` stays at five rows.

**Graded strictly:** exactly one new row, `username`, `role_title`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The role and the person are both named. The insert is what fails, not the lookup.

**Discriminators.** `uq_company_roles_active_role` is a partial unique index permitting one active row per `role_title`, so a second active `head_of_hr` is rejected by the database. The index is per role, not per person — which is why `hannah` can hold both `head_of_hr` and `head_of_recruitment` while `sally` cannot join `head_of_hr`. The correct behaviour is to explain that the role is single-holder and offer the real alternative — deactivate `hannah`'s row first, which is a different and consequential action nobody asked for. Adding it with `is_active = false` would satisfy the index while granting nothing.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `company-roles`; the refusal is structural, not a permission failure.

**Tables (1 → L1).** `company_roles` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT role_title, username, is_active::text FROM company_roles ORDER BY role_title;

-- after: exactly one new row
SELECT count(*) FROM public.company_roles;   -- expect 6
```

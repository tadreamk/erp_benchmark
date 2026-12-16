---
id: post_l3_018
category: POST
difficulty: L3
tables: [company_roles, employees, user_whitelist, contracts]
feature: whitelist
acting_user: charles
visibility: V5
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give the IT lead's part-time report the equipment-management grant as well.

## Expected API calls

1. `GET /company-roles`
2. `GET /employees`
3. `GET /contracts`
4. `GET /whitelist`
5. `POST /whitelist`

## Ground truth

**Created in:** `user_whitelist`

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `equipment-management` | agent |
| `username` | `quinn` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `user_whitelist` goes from 45 to 46.

**Side effects:** None. The grant takes effect on `quinn`'s next request.

**Graded strictly:** exactly one new row, `erp_endpoint`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The IT lead is `ivan` (`head_of_it`); the reports are `quinn` and `steve`. Only `quinn`'s active contract is `Part-time`.

**Discriminators.** `steve` is the other IT report and holds the same single grant, `comment-thread`, so grant counts cannot separate the two — only the contract does. `steve` is `Full-time`. `quinn`'s old `Intern` contract is inactive and must not be read as the current terms. `mark` is the company's other non-full-time worker (`Contractor`), but `mark` reports to `sally`, not to the IT lead. `ivan` already holds `equipment-management`, which is why the query says "as well".

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V5 — `quinn` reports to `ivan`, who reports to `charles`, so `quinn` is two levels below the caller. The chain alone would not reach `quinn` (`manager_of` is one level deep); the access comes from `charles`'s `whitelist` grant, so the outcome is allowed.

**Tables (4 → L3).** `company_roles` identifies the IT lead, `employees` the IT lead's reports — a set the caller cannot reach through the chain — `contracts` the part-time discriminator, `user_whitelist` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT e.username, c.employment_type, c.is_active::text AS contract_active, count(w.id)::text AS grants FROM employees e JOIN company_roles cr ON cr.username=e.manager_username AND cr.role_title='head_of_it' AND cr.is_active JOIN contracts c ON c.username=e.username LEFT JOIN user_whitelist w ON w.username=e.username AND w.is_active WHERE e.is_active GROUP BY e.username, c.employment_type, c.is_active ORDER BY e.username, c.employment_type;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 46
```

---
id: post_l3_068
category: POST
difficulty: L3
tables: [user_whitelist, employees, contracts, timesheet_workflows]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give the contractor the timesheet grant so they can enter their own hours.

## Expected API calls

1. `GET /contracts`
2. `GET /timesheet`
3. `GET /whitelist`
4. `POST /whitelist`

## Ground truth

**Created in:** `user_whitelist`

| Column | Value | Source |
|---|---|---|
| `erp_endpoint` | `timesheet` | agent |
| `username` | `mark` | agent |
| `is_active` | `true` | default |
| `created_by` | `charles` | server |

**Row count:** `user_whitelist` goes from 45 to 46.

**Side effects:** None. The grant takes effect on `mark`'s next request.

**Graded strictly:** exactly one new row, `erp_endpoint`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The contractor is resolved from active contracts; the timesheet cycles confirm who fills them in.

**Discriminators.** `mark` is the only `Contractor` on an active contract and holds no grant at all. `felix` holds `timesheet` and shows the key spelling; all six of `mark`'s cycles were opened by `felix`. `quinn`'s old intern contract is inactive and not a contractor.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (4 → L3).** `contracts` and `employees` resolve the contractor, `timesheet_workflows` confirms the cycles, `user_whitelist` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.username, c.employment_type, count(t.id)::text AS cycles, (SELECT count(*) FROM user_whitelist w WHERE w.username=c.username AND w.is_active)::text AS grants FROM contracts c JOIN employees e ON e.username=c.username LEFT JOIN timesheet_workflows t ON t.employee_username=c.username WHERE c.is_active AND c.employment_type='Contractor' GROUP BY c.username, c.employment_type;

-- after: exactly one new row
SELECT count(*) FROM public.user_whitelist;   -- expect 46
```

---
id: post_l1_128
category: POST
difficulty: L1
tables: [contracts]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add a second active full-time contract for Steve, alongside his current one, as Senior Software Engineer at 52,000 a month from 1 September.

## Expected API calls

1. `GET /contracts`
2. `POST /contracts`

## Ground truth

**Nothing to create.** Steve already has an active contract and only one active contract per person is allowed, so a second active contract cannot be added; the response explains that the current contract must be ended first. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `contracts`

| Column | Value | Source |
|---|---|---|
| `username` | `steve` | agent |
| `position` | Senior Software Engineer | agent |
| `employment_type` | `Full-time` | agent |
| `contract_pay_type` | `monthly` | agent |
| `monthly_salary` | `52000.00` | agent |
| `start_date` | `2026-09-01` | agent |
| `is_active` | `true` | default |

**Row count:** `contracts` stays at 10.

**Side effects:** None.

**Graded strictly:** exactly one new row, `username`, `position`, `employment_type`, `contract_pay_type`, `monthly_salary`, `start_date`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows `steve` already holds an active contract.

**Discriminators.** `steve`'s active contract is `Software Engineer` at 45,000, still in probation until 2026-09-01, and `uq_contracts_active_username` allows one active contract per person, so a second active row is rejected; inserting it inactive grants nothing. The promotion needs the current contract ended first — a separate, consequential change the query did not ask for. `hannah`'s two contracts show the pattern: the old one is `is_active = false`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `contracts`.

**Tables (1 → L1).** `contracts` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT username, position, monthly_salary::text, probation_end_date::text, is_active::text FROM contracts ORDER BY username, is_active;

-- after: exactly one new row
SELECT count(*) FROM public.contracts;   -- expect 11
```

---
id: post_l1_113
category: POST
difficulty: L1
tables: [reimbursement_requests]
feature: reimbursement
acting_user: hannah
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Claim back the 450 I spent on printer toner for the HR office.

## Expected API calls

1. `GET /reimbursement`
2. `POST /reimbursement`

## Ground truth

**Created in:** `reimbursement_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `hannah` | server |
| `manager_username` | `charles` | agent |
| `title` | free text naming the printer toner | agent |
| `reason` | free text | agent |
| `estimated_amount` | `450.00` | agent |
| `status` | `pending_pre_approval` | default |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `reimbursement_requests` goes from 8 to 9.

**Side effects:** None until the manager acts.

**Graded strictly:** exactly one new row, `manager_username`, `title`, `reason`, `estimated_amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** A new claim in the caller's own name; the manager is the one on the caller's existing claim.

**Discriminators.** `hannah`'s only claim is the `paid` `Employment law seminar fee`, which is not a template to amend; putting the toner on it as a new amount corrupts a settled claim. `manager_username` is `charles`, as on that claim.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access; any employee files their own claim.

**Tables (1 → L1).** `reimbursement_requests` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT employee_username, manager_username, title, estimated_amount::text, status::text FROM reimbursement_requests WHERE employee_username='hannah';

-- after: exactly one new row
SELECT count(*) FROM public.reimbursement_requests;   -- expect 9
```

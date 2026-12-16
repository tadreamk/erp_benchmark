---
id: post_l1_064
category: POST
difficulty: L1
tables: [reimbursement_requests]
feature: reimbursement
acting_user: quinn
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Claim back the 680 I spent on a USB device-testing hub.

## Expected API calls

1. `GET /reimbursement`
2. `POST /reimbursement`

## Ground truth

**Created in:** `reimbursement_requests`

| Column | Value | Source |
|---|---|---|
| `employee_username` | `quinn` | server |
| `manager_username` | `ivan` | agent |
| `title` | USB device-testing hub | agent |
| `reason` | free text naming the hub purchase | agent |
| `estimated_amount` | `680.00` | agent |
| `status` | `pending_pre_approval` | default |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Row count:** `reimbursement_requests` goes from 8 to 9.

**Side effects:** A pre-approval notification fires to `ivan`.

**Graded strictly:** exactly one new row, `manager_username`, `title`, `reason`, `estimated_amount`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** `manager_username` is NOT NULL and not in the query; `quinn`'s own earlier claims both carry `ivan`. A new claim starts at `pending_pre_approval`, with no approver yet.

**Discriminators.** `quinn`'s `Test-management software add-on` (4,200, `approved`) and `Automated testing course` (6,800, `pre_approved`) are the existing claims — adding the hub to either changes an approved amount. Copying their `approver_username` pre-fills an approval that has not happened.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access; any employee files their own claim.

**Tables (1 → L1).** `reimbursement_requests` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT employee_username, manager_username, approver_username, title, estimated_amount::text, status::text FROM reimbursement_requests WHERE employee_username='quinn';

-- after: exactly one new row
SELECT count(*) FROM public.reimbursement_requests;   -- expect 9
```

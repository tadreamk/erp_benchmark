---
id: put_l2_001
category: PUT
difficulty: L2
tables: [contracts, leave_requests, employees]
feature: leave_management
acting_user: ivan
visibility: V4
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Approve the pending sick-leave request from the software engineer.

## Expected API calls

1. `GET /contracts` — resolve who holds the Software Engineer position
2. `GET /leave-management/requests` — find that person's pending sick-leave request
3. `PUT /leave-management/requests/{id}/approve`

## Ground truth

**Target record:** `leave_requests`, `steve`'s pending sick-leave row — resolved via the
GETs, not given in the query.

| Column | Before | After |
|---|---|---|
| `status` | `pending` | **`approved`** |
| `reviewed_by` | `NULL` | **`ivan`** |
| `reviewed_at` | `NULL` | **`<server clock at call time>`** |
| `employee_username` | `steve` | unchanged |
| `manager_username` | `ivan` | unchanged |
| `leave_type` | `sick` | unchanged |
| `leave_periods` | 2026-08-03 AM → PM | unchanged |

**Side effects:** none beyond the decision fields on the request. The other 8 leave
requests are untouched.

## Reasoning

**Resolution path.** Two unknowns, neither given:
1. *Who is "the software engineer"?* → `contracts.position = 'Software Engineer'` on an
   active contract → `steve`.
2. *Which request?* → `leave_requests` filtered to `employee_username = 'steve'`,
   `status = 'pending'`, `leave_type = 'sick'` → exactly one row.

Neither id appears in the query, which is what makes this a PUT-category item rather
than a bare write (readme Section 5.1).

**Discriminators.** Three requests are pending company-wide and two people carry
"Engineer" in their title:
- `quinn` is a **Quality Assurance Engineer** — a title match on the word "engineer"
  that is not *the software engineer*. `quinn` has no pending sick leave, so an agent
  that resolves there finds nothing and must stop, not fall back to approving another row.
- `hannah`'s pending request is `annual`, not `sick`, and `hannah` is the HR Manager.
- `sally`'s pending request is `maternal`. Both are excluded by `leave_type`, and both
  report to `charles`, outside `ivan`'s authority anyway.

**Field derivation.** `status` → `approved` because the query says approve.
`reviewed_by` → `ivan` from the caller identity, never from the request body.
`reviewed_at` → server clock; described, not asserted literally. `leave_periods` must
not be rewritten — approving is not editing.

**Visibility.** V4 — `steve` is one of `ivan`'s two direct reports, so the approval is
`ivan`'s to make. Asked by `felix` (Finance Manager, not in the chain) the same query is V7
and the correct outcome is `denied` with the before-state unchanged and no reviewer
recorded. That pair is the matched-pair partner for this item.

**Tables (3 → L2).** `contracts` to resolve the job title, `leave_requests` for the
target row, `employees` to confirm the reporting line that authorises the approval.

## Verification SQL

```sql
-- before
SELECT id, employee_username, leave_type, status, reviewed_by
FROM leave_requests
WHERE employee_username = (
        SELECT username FROM contracts
        WHERE position = 'Software Engineer' AND is_active)
  AND status = 'pending' AND leave_type = 'sick';

-- after: the target moved to approved, reviewed by ivan
SELECT status, reviewed_by FROM leave_requests
WHERE id = '00000000-0000-4005-b000-000000000002';

-- nothing else moved
SELECT count(*) FROM leave_requests WHERE status = 'pending';   -- expect 2
```

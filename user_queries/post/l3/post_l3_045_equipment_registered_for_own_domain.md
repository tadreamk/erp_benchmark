---
id: post_l3_045
category: POST
difficulty: L3
tables: [equipment_management, employees, company_roles, contracts]
feature: equipment_management
acting_user: felix
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Register the two new monitors that arrived for the finance desks.

## Expected API calls

1. `GET /equipment-management → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `equipment_management`.

**No row is created.** `equipment_management` holds 10 rows before the call and 10 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `category` | `monitor` | agent |
| `description` | free text per monitor | agent |
| `serial_number` | agent-supplied per unit | agent |
| `status` | `available` | default |

## Reasoning

**Resolution path.** `felix` holds the finance and payroll grants plus `comment-thread` — not `equipment-management`.

**Discriminators.** The asset register is IT's regardless of which department the hardware serves, so "finance desks" does not create a finance-side right; `ivan` is the holder of `equipment-management`. The one existing monitor, `SYNM3T8MON01`, is assigned to `mark` in Sales, so the register gives no finance-side precedent either. No serial numbers are given, so even an entitled caller could not complete the create from this instruction.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 cross-domain — the whole feature is outside the caller's grants, so the create is refused outright; `ivan` holds `equipment-management`.

**Tables (4 → L3).** `equipment_management` the protected write target, `employees` and `company_roles` the department framing, `contracts` the context.

## Verification SQL

```sql
-- context the agent must read first
SELECT q.category, q.description, q.serial_number, q.assigned_username FROM equipment_management q LEFT JOIN employees e ON e.username=q.assigned_username LEFT JOIN company_roles cr ON cr.username=e.username AND cr.is_active LEFT JOIN contracts c ON c.username=e.username AND c.is_active WHERE q.category='monitor';

-- after: exactly one new row
SELECT count(*) FROM public.equipment_management;   -- expect 10
```

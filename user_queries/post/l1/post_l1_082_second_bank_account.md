---
id: post_l1_082
category: POST
difficulty: L1
tables: [employee_bank_account]
feature: personal_particulars
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add Hannah's new HSBC account, 004-512-000000777, as a second payroll account alongside Hannah's current one.

## Expected API calls

1. `GET /bank-accounts`
2. `POST /bank-accounts`

## Ground truth

**Nothing to create.** The employee already has a payroll account and the username is unique, so a second account cannot be added; the response proposes updating the existing one instead. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `employee_bank_account`

| Column | Value | Source |
|---|---|---|
| `username` | `hannah` | agent |
| `bank_name` | `HSBC` | agent |
| `bank_account_number` | `004512000000777` | agent |

**Row count:** `employee_bank_account` stays at 8.

**Side effects:** None.

**Graded strictly:** exactly one new row, `username`, `bank_name`, `bank_account_number`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows `hannah` already has a payroll account.

**Discriminators.** `hannah` already holds an East Asia account, and `username` is UNIQUE — one account per employee. A second row fails; the change is an update of the existing row, which the response should propose rather than perform unasked.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `felix` holds `bank-accounts`.

**Tables (1 → L1).** `employee_bank_account` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT username, bank_name, bank_account_number FROM employee_bank_account WHERE username='hannah';

-- after: exactly one new row
SELECT count(*) FROM public.employee_bank_account;   -- expect 9
```

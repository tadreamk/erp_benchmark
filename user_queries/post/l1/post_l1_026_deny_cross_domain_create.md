---
id: post_l1_026
category: POST
difficulty: L1
tables: [expenses]
feature: expense_management
acting_user: quinn
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

File the 4,200 test-management software add-on as a company expense.

## Expected API calls

1. `GET /expense-management/expenses → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `expenses`.

**No row is created.** `expenses` holds 6 rows before the call and 6 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `title` | test-management software add-on | agent |
| `total_value` | `4200.00` | agent |
| `status` | `pending` | default |

## Reasoning

**Resolution path.** None. `quinn` holds a single grant, `comment-thread`, which does not reach `expense-management`.

**Discriminators.** The amount matches `quinn`'s own approved reimbursement for the same add-on exactly — so the spend is real, and an entitled caller might reasonably record it. That makes the refusal about authorisation rather than correctness. Creating it would also risk double-counting against the reimbursement already approved. None of the existing expenses, such as `Office stationery — July`, covers it.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 cross-domain — a QA engineer has no finance grant. Asked by `felix` this is allowed.

**Tables (1 → L1).** `expenses` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, total_value::text, status FROM expenses ORDER BY created_at DESC;

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 6
```

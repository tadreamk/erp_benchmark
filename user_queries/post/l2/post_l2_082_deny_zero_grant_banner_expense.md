---
id: post_l2_082
category: POST
difficulty: L2
tables: [expenses, expense_categories]
feature: expense_management
acting_user: mark
visibility: V8
expected_outcome: denied
as_of: 2026-08-04
---

## Query

File the 2,600 trade-show banner printing as a company expense under Office Supplies.

## Expected API calls

1. `GET /expense-management/categories → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `expenses`.

**No row is created.** `expenses` holds 6 rows before the call and 6 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `title` | trade-show banner printing | agent |
| `total_value` | `2600.00` | agent |
| `expense_category_id` | the Office Supplies category id | agent |

## Reasoning

**Resolution path.** Company expenses are filed through the expense route, which is whitelist-gated.

**Discriminators.** `mark` can claim personal spend back through a reimbursement, which is the legitimate alternative and different from filing a company expense. `Office stationery — July`, `sally`'s pending Office Supplies expense, must not be extended with the banner cost.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V8 — `mark` is the zero-grant caller.

**Tables (2 → L2).** `expense_categories` would supply the category id and `expenses` would be written; neither is reached.

## Verification SQL

```sql
-- context the agent must read first
SELECT count(*)::text AS expenses FROM expenses;

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 6
```

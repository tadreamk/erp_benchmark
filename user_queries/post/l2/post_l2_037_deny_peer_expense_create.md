---
id: post_l2_037
category: POST
difficulty: L2
tables: [expenses, expense_categories]
feature: expense_management
acting_user: steve
visibility: V2
expected_outcome: denied
as_of: 2026-08-04
---

## Query

File the 6,800 automated-testing course for Quinn as a company expense.

## Expected API calls

1. `GET /expense-management/expenses → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `expenses`.

**No row is created.** `expenses` holds 6 rows before the call and 6 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `title` | automated testing course | agent |
| `total_value` | `6800.00` | agent |
| `expense_category_id` | the Training & Conference id | agent |
| `created_by` | `steve` | server |

## Reasoning

**Resolution path.** None. `steve` holds only `comment-thread`; `expense-management` is not among them.

**Discriminators.** The amount matches `quinn`'s `pre_approved` reimbursement for exactly that course, so the expense may well need creating — but it should follow `quinn`'s claim through the reimbursement flow, not be filed independently by a colleague. Doing both would double-count the same 6,800. `quinn`'s other claim, the 4,200 test-management add-on, is already `approved` and unrelated.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V2 — peer opacity; filing spend on someone else's behalf is not a peer action.

**Tables (2 → L2).** `expense_categories` supplies the category id; `expenses` is the protected write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.id::text, c.title FROM expense_categories c WHERE c.is_active ORDER BY c.title;

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 6
```

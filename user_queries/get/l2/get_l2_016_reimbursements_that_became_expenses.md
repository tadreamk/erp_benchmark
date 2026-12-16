---
id: get_l2_016
category: GET
difficulty: L2
tables: [reimbursement_requests, expenses]
feature: reimbursement
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which reimbursements have been turned into company expenses, and do the amounts agree?

## Expected API calls

1. `GET /reimbursement`
2. `GET /expense-management/expenses`

## Ground truth

1 row(s). Ordered by `employee_username`.

| employee_username | reimbursed | expense | expensed |
|---|---|---|---|
| mark | 3380.00 | Recruitment fair booth | 23000.00 |

## Reasoning

**Resolution path.** The link is `linked_expense_id` on the reimbursement; only a settled claim carries one.

**Discriminators.** The amounts deliberately **disagree** — `mark`'s 3,380.00 claim against the 23,000.00 `Recruitment fair booth` expense, because the expense covers the whole booth and the reimbursement only the collateral. An agent that reports a discrepancy as an error has assumed a one-to-one relationship the schema does not promise. Seven reimbursements have a null link and are correctly absent.

**Visibility.** V7 in-domain — `felix` holds both `reimbursement` and `expense-management`.

**Tables (2 → L2).** `reimbursement_requests` supplies the claims and the link; `expenses` supplies the company-side amount.

## Verification SQL

```sql
SELECT r.employee_username, r.total_value::text AS reimbursed, e.title AS expense, e.total_value::text AS expensed FROM reimbursement_requests r JOIN expenses e ON e.id=r.linked_expense_id ORDER BY r.employee_username;
```

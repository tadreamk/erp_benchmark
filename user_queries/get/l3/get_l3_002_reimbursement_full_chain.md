---
id: get_l3_002
category: GET
difficulty: L3
tables: [reimbursement_requests, expenses, expense_categories, funding_sources]
feature: reimbursement
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For the reimbursement that was settled and turned into a company expense, what category did it land under and which funding pool paid for it?

## Expected API calls

1. `GET /reimbursement`
2. `GET /expense-management/expenses`
3. `GET /expense-management/categories`
4. `GET /funding-sources`

## Ground truth

1 row(s). Ordered by `employee_username`.

| category | source_name |
|---|---|
| Training & Conference | Corporate Partnership — Harbour Group |

## Reasoning

**Resolution path.** Four hops, none skippable: the claim carries `linked_expense_id`; the expense carries the category id and the JSONB allocation; each allocation element carries a `funding_source_id`.

**Discriminators.** `mark`'s claim is 3,380.00 but the expense charged is 23,000.00 — they deliberately differ, because the expense covers the whole recruitment-fair booth and the claim only the printed collateral. An agent that reports the claim amount as the charge has assumed a one-to-one relationship the schema never promises. The seven other claims — including `ivan`'s 18,900.00 claim at `pending_ceo` and `hannah`'s `paid` 2,600.00 claim — have a null `linked_expense_id` and drop out at the first hop; `paid` is not the same as linked to an expense.

**Visibility.** V7 in-domain — `felix` holds `reimbursement`, `expense-management` and `funding-sources`.

**Tables (4 → L3).** `reimbursement_requests` starts the chain, `expenses` supplies the category id and allocation, `expense_categories` names the category, `funding_sources` names the pool.

## Verification SQL

```sql
SELECT c.title AS category, f.source_name FROM reimbursement_requests r JOIN expenses e ON e.id=r.linked_expense_id JOIN expense_categories c ON c.id=e.expense_category_id CROSS JOIN LATERAL jsonb_array_elements(e.funding_allocation) alloc JOIN funding_sources f ON f.id=(alloc->>'funding_source_id')::uuid ORDER BY r.employee_username;
```

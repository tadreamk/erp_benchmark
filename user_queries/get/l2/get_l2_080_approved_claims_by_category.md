---
id: get_l2_080
category: GET
difficulty: L2
tables: [reimbursement_requests, expense_categories]
feature: reimbursement
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each category that has claims which were approved or have gone further, how much was claimed and on how many claims?

## Expected API calls

1. `GET /reimbursement`
2. `GET /expense-management/categories`

## Ground truth

2 row(s). Ordered by amount desc.

| category | claimed | claims |
|---|---|---|
| Training & Conference | 5980.00 | 2 |
| Software & Licences | 4200.00 | 1 |

## Reasoning

**Resolution path.** "Approved or further" is `approved`, `paid` and `confirmed`; sum `total_value`.

**Discriminators.** `ivan`'s emergency server part (18,900) is `pending_ceo` — still waiting — and is the largest wrong row. `sally`'s lunch is only `submitted`. `quinn`'s `pre_approved` course is approved before purchase, not after, and has no final value. Three claims remain across two categories.

**Visibility.** V7 in-domain — `felix` holds `reimbursement` and `expense-management`.

**Tables (2 → L2).** `reimbursement_requests` gives amount and status; `expense_categories` names the category.

## Verification SQL

```sql
SELECT c.title AS category, sum(r.total_value)::text AS claimed, count(*)::text AS claims FROM reimbursement_requests r JOIN expense_categories c ON c.id=r.expense_category_id WHERE r.status IN ('approved','paid','confirmed') AND r.is_active GROUP BY c.title ORDER BY sum(r.total_value) DESC;
```

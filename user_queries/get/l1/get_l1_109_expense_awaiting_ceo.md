---
id: get_l1_109
category: GET
difficulty: L1
tables: [expenses]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which expenses are sitting with the CEO for approval?

## Expected API calls

1. `GET /expense-management/expenses`

## Ground truth

1 row(s). Ordered by `title`.

| title |
|---|
| Annual analytics platform licence |

## Reasoning

**Resolution path.** `ceo_approval` is the status for an expense waiting on the CEO.

**Discriminators.** The two `pending` expenses are waiting on Finance, not the CEO. The two `finished` ones were approved by `charles` already. Only the analytics licence is with the CEO.

**Visibility.** V7 in-domain. This is the **allowed half of a matched pair**: the identical query asked by `hannah` (get_l1_110) is denied.

**Tables (1 → L1).** `expenses` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM expenses WHERE status='ceo_approval' AND is_active ORDER BY title;
```

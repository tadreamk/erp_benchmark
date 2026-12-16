---
id: get_l2_064
category: GET
difficulty: L2
tables: [comments, expenses]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which expenses has someone commented on, and where is each expense up to?

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /comment-thread`

## Ground truth

1 row(s). Ordered by `title`.

| title | status |
|---|---|
| Annual analytics platform licence | ceo_approval |

## Reasoning

**Resolution path.** Join comments to expenses through the polymorphic key, filtered to `entity_type = 'expense'`.

**Discriminators.** One expense has a comment: the analytics licence, still at `ceo_approval`. The comment on `ivan`'s emergency server part is on a **reimbursement**, not an expense, even though it is about a hardware purchase.

**Visibility.** V7 in-domain — `felix` holds `expense-management` and `comment-thread`.

**Tables (2 → L2).** `comments` gives who commented; `expenses` gives the status.

## Verification SQL

```sql
SELECT x.title, x.status FROM comments c JOIN expenses x ON x.id=c.entity_id WHERE c.entity_type='expense' AND c.is_active ORDER BY x.title;
```

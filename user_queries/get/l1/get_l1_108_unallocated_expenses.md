---
id: get_l1_108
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

Which expenses have not been charged to any funding source?

## Expected API calls

1. `GET /expense-management/expenses`

## Ground truth

1 row(s). Ordered by `title`.

| title |
|---|
| Office stationery — July |

## Reasoning

**Resolution path.** An empty `funding_allocation` array means no funding source; live expenses only.

**Discriminators.** `Duplicate taxi claim` also has an empty allocation but is deactivated. The analytics licence is split across two sources and the other three carry one each. Only `Office stationery — July` remains.

**Visibility.** V7 in-domain — `felix` holds `expense-management`.

**Tables (1 → L1).** `expenses` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM expenses WHERE funding_allocation = '[]'::jsonb AND is_active ORDER BY title;
```

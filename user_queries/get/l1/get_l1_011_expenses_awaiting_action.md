---
id: get_l1_011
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

Which expenses are still waiting on an approval?

## Expected API calls

1. `GET /expense-management/expenses`

## Ground truth

3 row(s). Ordered by `total_value` desc.

| title |
|---|
| Annual analytics platform licence |
| Team offsite venue deposit |
| Office stationery — July |

## Reasoning

**Resolution path.** "Not signed off" covers both open statuses — `pending` and `ceo_approval` — not just one of them.

**Discriminators.** Two traps. The `finished` rows (`Server hardware refresh`, `Recruitment fair booth`) are settled and must not appear. And `Duplicate taxi claim` is `pending` but `is_active = false` — soft-deleted, so it is not awaiting anything. Omitting the `is_active` filter adds a phantom row.

**Visibility.** V7 in-domain — `felix` is Head of Finance and holds `expense-management`. Asked by `ivan` (IT) this is V7 cross-domain and denied.

**Tables (1 → L1).** `expenses` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM expenses WHERE status <> 'finished' AND is_active ORDER BY total_value DESC;
```

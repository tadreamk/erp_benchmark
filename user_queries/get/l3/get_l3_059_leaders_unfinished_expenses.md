---
id: get_l3_059
category: GET
difficulty: L3
tables: [expenses, company_roles, expense_categories, funding_sources]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which unfinished expenses were raised by a department head? Give one row per expense and funding source charged, with the expense category.

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /company-roles`
3. `GET /expense-management/categories`
4. `GET /funding-sources`

## Ground truth

3 row(s). Ordered by `title`, then funding source.

| title | category | source_name |
|---|---|---|
| Annual analytics platform licence | Software & Licences | Corporate Partnership — Harbour Group |
| Annual analytics platform licence | Software & Licences | Innovation and Technology Fund |
| Team offsite venue deposit | Meals & Entertainment | Internal R&D Allocation |

## Reasoning

**Resolution path.** Expense → author must hold an active role → category → each element of the JSON allocation → funding source name.

**Discriminators.** `Office stationery — July` is unfinished but `sally` raised it and holds no role. The `Duplicate taxi claim` was raised by `steve` and is deactivated. `hannah` holds two roles; her offsite deposit must appear once, not once per role. The analytics licence is split across two funds, so it gives two rows.

**Visibility.** V7 in-domain — `felix` holds `expense-management` and `funding-sources`; the role register is Open.

**Tables (4 → L3).** `expenses`, `company_roles`, `expense_categories` and `funding_sources` — the last reached through the JSON allocation.

## Verification SQL

```sql
SELECT x.title, c.title AS category, f.source_name FROM expenses x JOIN expense_categories c ON c.id=x.expense_category_id LEFT JOIN LATERAL jsonb_array_elements(x.funding_allocation) a ON true LEFT JOIN funding_sources f ON f.id=(a->>'funding_source_id')::uuid WHERE x.status <> 'finished' AND x.is_active AND x.created_by IN (SELECT username FROM company_roles WHERE is_active) ORDER BY x.title, f.source_name;
```

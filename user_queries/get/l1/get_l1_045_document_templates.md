---
id: get_l1_045
category: GET
difficulty: L1
tables: [templates]
feature: document_templates
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

What document templates can we send out?

## Expected API calls

1. `GET /document-templates`

## Ground truth

4 row(s). Ordered by `category`, `title`.

| title |
|---|
| Employment Contract |
| Hourly Payslip |
| Payslip |
| Handbook Acknowledgement |

## Reasoning

**Resolution path.** All templates are active in this dataset, so the filter is a no-op — but it is still correct to apply it, because a retired template must never be offered on a send.

**Discriminators.** The near-miss is treating `Payslip` and `Hourly Payslip` as one template. They are distinct rows with different field sets, and the hourly one is only valid for hourly-paid staff — today, `mark`.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM templates WHERE is_active ORDER BY category, title;
```

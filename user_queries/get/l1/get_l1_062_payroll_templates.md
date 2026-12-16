---
id: get_l1_062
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

Which document templates are used for payroll?

## Expected API calls

1. `GET /document-templates`

## Ground truth

2 row(s). Ordered by `title`.

| title |
|---|
| Hourly Payslip |
| Payslip |

## Reasoning

**Resolution path.** Templates carry a `category`; payroll documents are the `finance` category.

**Discriminators.** `Employment Contract` is the near-miss: it carries the salary terms, but its category is `contract` and it is not a payroll document. `Handbook Acknowledgement` is an `onboarding` template. `Payslip` and `Hourly Payslip` are both payroll templates and both belong in the answer — they are separate rows, not one template with two names.

**Visibility.** V6 — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM templates WHERE category='finance' AND is_active ORDER BY title;
```

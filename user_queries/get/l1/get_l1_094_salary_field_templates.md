---
id: get_l1_094
category: GET
difficulty: L1
tables: [templates]
feature: document_templates
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which document templates ask for a monthly salary figure?

## Expected API calls

1. `GET /document-templates`

## Ground truth

2 row(s). Ordered by `title`.

| title |
|---|
| Employment Contract |
| Payslip |

## Reasoning

**Resolution path.** Each template's `fields` array lists its fields; the salary field is the one with key `salary_amount`.

**Discriminators.** The `Hourly Payslip` is the trap: it is a pay document, but it asks for `total_hours` and `hourly_rate`, not a monthly salary. The `Handbook Acknowledgement` asks for a name, a date and a signature only. The `Employment Contract` is not in the finance category but does carry `salary_amount`.

**Visibility.** V7 in-domain — `hannah` holds `document-templates`.

**Tables (1 → L1).** `templates` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT title FROM templates WHERE is_active AND fields @> '[{"field_key":"salary_amount"}]' ORDER BY title;
```

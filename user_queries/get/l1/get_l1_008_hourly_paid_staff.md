---
id: get_l1_008
category: GET
difficulty: L1
tables: [contracts]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which staff are paid by the hour rather than on a monthly salary?

## Expected API calls

1. `GET /contracts`

## Ground truth

1 row(s). Ordered by `username`.

| username |
|---|
| mark |

## Reasoning

**Resolution path.** `contract_pay_type` is the discriminating column; `hourly_rate` being non-null is a consequence, not the test.

**Discriminators.** `mark`, the contractor, is the only hourly row. Every other active contract — `steve`'s and `quinn`'s included — is `monthly` with a null `hourly_rate`. The subtle wrong route is filtering on `hourly_rate IS NOT NULL` — it happens to give the same answer here, but it is testing the symptom rather than the field of record.

**Visibility.** V6 — org-wide for the head of HR.

**Tables (1 → L1).** `contracts` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username FROM contracts WHERE contract_pay_type='hourly' AND is_active ORDER BY username;
```

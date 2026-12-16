---
id: get_l1_117
category: GET
difficulty: L1
tables: [leave_requests]
feature: leave_management
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which leave requests came with a supporting document?

## Expected API calls

1. `GET /leave-management/requests`

## Ground truth

2 row(s). Ordered by `created_at`.

| employee_username | leave_type |
|---|---|
| sally | maternal |
| steve | sick |

## Reasoning

**Resolution path.** `supporting_document_urls` is a JSON array; a request has a document when the array is non-empty.

**Discriminators.** Two requests carry a document: `sally`'s maternity notice and `steve`'s medical certificate. `steve`'s swap-off has a second date range in `swap_work_periods`, which is not a document.

**Visibility.** V6 — `hannah` holds `leave-management`.

**Tables (1 → L1).** `leave_requests` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT employee_username, leave_type FROM leave_requests WHERE jsonb_array_length(supporting_document_urls) > 0 ORDER BY created_at;
```

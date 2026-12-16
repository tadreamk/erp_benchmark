---
id: get_l1_101
category: GET
difficulty: L1
tables: [notifications]
feature: notification
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

How many notifications went out each month?

## Expected API calls

1. `GET /notification-settings/notifications`

## Ground truth

5 row(s). Ordered by month.

| month | notifications |
|---|---|
| 2026-04 | 1 |
| 2026-05 | 1 |
| 2026-06 | 2 |
| 2026-07 | 21 |
| 2026-08 | 5 |

## Reasoning

**Resolution path.** Bucket `created_at` by calendar month and count.

**Discriminators.** July dominates with 21 rows, but 18 of them are the bulk mention tail on `Rebuild the customer dashboard`, all sent to `quinn` within one day. Counting recipient rows instead of notifications gives different numbers — the new-application notification of 2 August went to two people.

**Visibility.** V6.

**Tables (1 → L1).** `notifications` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT to_char(created_at,'YYYY-MM') AS month, count(*)::text AS notifications FROM notifications GROUP BY 1 ORDER BY 1;
```

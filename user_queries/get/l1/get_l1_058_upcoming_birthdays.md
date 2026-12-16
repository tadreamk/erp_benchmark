---
id: get_l1_058
category: GET
difficulty: L1
tables: [employee_personal_particular]
feature: personal_particulars
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Whose birthday is still to come this year?

## Expected API calls

1. `GET /personal-particulars`

## Ground truth

2 row(s). Ordered by month and day of birth.

| username | date_of_birth |
|---|---|
| hannah | 1985-09-03 |
| sally | 1988-11-08 |

## Reasoning

**Resolution path.** "Still to come this year" compares month and day with `as_of` (2026-08-04); the birth year plays no part.

**Discriminators.** Comparing whole dates instead of month-and-day returns nobody, because every birth date is decades before `as_of`. The other 6 staff had their birthdays earlier in 2026 — `ivan` on 15 June is the most recent and the nearest miss, then `steve` on 19 May. `candy` is not staff and has no particulars row.

**Visibility.** V6 — `hannah` holds `head_of_hr` and `personal-particulars`.

**Tables (1 → L1).** `employee_personal_particular` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT username, date_of_birth::text FROM employee_personal_particular WHERE to_char(date_of_birth,'MM-DD') > '08-04' ORDER BY to_char(date_of_birth,'MM-DD');
```

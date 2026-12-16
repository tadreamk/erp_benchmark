---
id: get_l1_113
category: GET
difficulty: L1
tables: [funding_sources]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which funding sources have already passed their end date?

## Expected API calls

1. `GET /funding-sources`

## Ground truth

1 row(s). Ordered by `end_date`.

| source_name |
|---|
| Community Donation Pool |

## Reasoning

**Resolution path.** Compare `end_date` with `as_of`.

**Discriminators.** `Internal R&D Allocation` has no end date — open-ended, not lapsed. `Corporate Partnership — Harbour Group` ends on 31 December 2026, still ahead. Only the `Community Donation Pool` ended, in December 2025.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT source_name FROM funding_sources WHERE end_date < DATE '2026-08-04' ORDER BY end_date;
```

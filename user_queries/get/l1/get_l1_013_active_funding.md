---
id: get_l1_013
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

What funding do we currently have available to draw against?

## Expected API calls

1. `GET /funding-sources`

## Ground truth

3 row(s). Ordered by `total_approved` desc.

| source_name | total_approved |
|---|---|
| Series A Investment Tranche | 6000000.00 |
| Innovation and Technology Fund | 2400000.00 |
| Corporate Partnership — Harbour Group | 850000.00 |

## Reasoning

**Resolution path.** "Available to draw against" is `status = 'active'` — the `FundingStatusEnum` member for live funding.

**Discriminators.** `Internal R&D Allocation` is `pending` — approved in principle, not yet drawable. `Community Donation Pool` is `completed` — spent. Both are excluded, and both are tempting if the question is read as "all funding we have".

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT source_name, total_approved::text FROM funding_sources WHERE status='active' ORDER BY total_approved::numeric DESC;
```

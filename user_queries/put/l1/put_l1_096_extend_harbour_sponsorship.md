---
id: put_l1_096
category: PUT
difficulty: L1
tables: [funding_sources]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Harbour Group have extended their sponsorship to the end of March 2027 — update the end date.

## Expected API calls

1. `GET /funding-sources`
2. `PUT /funding-sources/{id}`

## Ground truth

**Target record:** one row in `funding_sources`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `end_date` | `2026-12-31` | **`2027-03-31`** |
| `source_name` | `Corporate Partnership — Harbour Group` | unchanged |
| `provider` | `Harbour Group Holdings` | unchanged |
| `status` | `active` | unchanged |

**Side effects:** None.

`funding_sources` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** The provider resolves the `Corporate Partnership — Harbour Group` source, ending 2026-12-31.

**Discriminators.** Harbour Group is also a customer (`LO Wai Kin`), which is the near-miss for an agent that searches every table for the name. The ITF grant ends in 2027 already and is not the subject. The status stays `active`.

**Field derivation.** `end_date` → `2027-03-31`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (1 → L1).** `funding_sources` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT source_name, provider, end_date::text, status FROM funding_sources WHERE provider ILIKE '%Harbour Group%';
```

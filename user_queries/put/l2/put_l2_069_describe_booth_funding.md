---
id: put_l2_069
category: PUT
difficulty: L2
tables: [funding_sources, expenses]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The pool that paid for the recruitment fair booth also covers recruitment events now — change its description to "Corporate sponsorship earmarked for the analytics workstream and recruitment events."

## Expected API calls

1. `GET /expense-management/expenses`
2. `GET /funding-sources`
3. `PUT /funding-sources/{id}`

## Ground truth

**Target record:** one row in `funding_sources`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `description` | `Corporate sponsorship earmarked for the analytics workstream.` | **`Corporate sponsorship earmarked for the analytics workstream and recruitment events.`** |
| `source_name` | `Corporate Partnership — Harbour Group` | unchanged |

**Side effects:** None.

`funding_sources` holds 5 rows; exactly one changes.

## Reasoning

**Resolution path.** The booth is charged in full to `Corporate Partnership — Harbour Group`.

**Discriminators.** `Annual analytics platform licence` draws on the same pool and on the `Innovation and Technology Fund`, and the ITF grant is the near-miss for an agent that picks the first source of the first expense it finds. The new text keeps the analytics purpose and adds recruitment events.

**Field derivation.** `description` → `Corporate sponsorship earmarked for the analytics workstream and recruitment events.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`.

**Tables (2 → L2).** `expenses` locates the booth; `funding_sources` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT f.source_name, f.description FROM funding_sources f JOIN expenses x ON x.funding_allocation @> jsonb_build_array(jsonb_build_object('funding_source_id', f.id::text)) WHERE x.title ILIKE '%Recruitment fair%';
```

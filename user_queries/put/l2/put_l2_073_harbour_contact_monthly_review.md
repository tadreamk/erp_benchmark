---
id: put_l2_073
category: PUT
difficulty: L2
tables: [customers, funding_sources]
feature: customer_profile_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The contact at the company behind our corporate sponsorship wants monthly reviews now — change the note to "Primary sponsor contact. Prefers a monthly review cadence."

## Expected API calls

1. `GET /funding-sources`
2. `GET /customer-management`
3. `PUT /customer-management/{id}`

## Ground truth

**Target record:** one row in `customers`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `note` | `Primary sponsor contact. Prefers a quarterly review cadence.` | **`Primary sponsor contact. Prefers a monthly review cadence.`** |
| `first_name` | `Wai Kin` | unchanged |
| `last_name` | `LO` | unchanged |
| `company_name` | `Harbour Group Holdings` | unchanged |

**Side effects:** None.

`customers` holds 8 rows; exactly one changes.

## Reasoning

**Resolution path.** The corporate sponsor's provider is Harbour Group Holdings, and its contact is `LO Wai Kin`.

**Discriminators.** Only the cadence changes; the rest of the note stays. `Pearl Delta Manufacturing` shares a name with the Series A investor, `Pearl Delta Ventures`, but that is an investment, not the corporate sponsorship, and the companies differ.

**Field derivation.** `note` → `Primary sponsor contact. Prefers a monthly review cadence.`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` holds `funding-sources` and `customer-management`.

**Tables (2 → L2).** `funding_sources` names the sponsor; `customers` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT c.first_name, c.last_name, c.company_name, c.note FROM customers c JOIN funding_sources f ON f.provider=c.company_name WHERE f.funding_type='corporate';
```

---
id: put_l1_023
category: PUT
difficulty: L1
tables: [contracts]
feature: employee
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Give Steve a rise to 50,000 a month.

## Expected API calls

1. `GET /contracts`
2. `PUT /contracts/{id}`

## Ground truth

**Target record:** one row in `contracts`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `monthly_salary` | `45000.00` | **`50000.00`** |
| `username` | `steve` | unchanged |
| `position` | `Software Engineer` | unchanged |

**Side effects:** None. Changing a salary does not write a notification in this dataset.

`contracts` holds 10 rows; exactly one changes.

## Reasoning

**Resolution path.** `steve` has one active contract, the Software Engineer one at 45,000 a month; the rise changes `monthly_salary` on that row.

**Discriminators.** Only the active contract may change. `quinn`'s old intern contract and `hannah`'s HR Executive contract are inactive and belong to other people, and `ivan`'s contract at 80,000 is `steve`'s manager's, not `steve`'s. Writing a new contract row instead of updating the active one would leave two live salaries for the same person.

**Field derivation.** `monthly_salary` → `50000.00`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `hannah` holds `head_of_hr` and the `contracts` grant, so Compensation-tier writes are hers to make. Asked by `ivan`, `steve`'s manager, the same write is denied: a manager can see a report's work but not their pay.

**Tables (1 → L1).** `contracts` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, position, monthly_salary::text FROM contracts WHERE username='steve' AND is_active;
```

---
id: put_l2_022
category: PUT
difficulty: L2
tables: [employees, company_roles, expenses]
feature: expense_management
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The expense our Head of Finance raised that is waiting on me — approve it.

## Expected API calls

1. `GET /company-roles`
2. `GET /expense-management/expenses`
3. `PUT /expense-management/expenses/{id}`

## Ground truth

**Target record:** one row in `expenses`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `ceo_approval` | **`finished`** |
| `approved_by` | `_(not selected)_` | **`charles`** |
| `approved_at` | `_(not selected)_` | **`<server clock at call time>`** |
| `title` | `Annual analytics platform licence` | unchanged |
| `total_value` | `96000.00` | unchanged |

**Side effects:** An `expense_approved` notification fires to `felix`.

`expenses` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** The role resolves to `felix`; among the expenses `felix` created, only one sits at `ceo_approval`.

**Discriminators.** `Server hardware refresh` is the other large expense and is already `finished` — but it was raised by `ivan`, not the Head of Finance, so approving it again is both the wrong author and a no-op. `Team offsite venue deposit` is `pending` and was created by `hannah`, so it is neither `felix`'s nor at the CEO stage.

**Field derivation.** `status` → `finished`, `approved_by` → `charles`, `approved_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V6 — `charles` is the approval authority at this stage.

**Tables (3 → L2).** `company_roles` resolves the role to a person, `employees` bridges to the creator column, `expenses` is the write target.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT x.title, x.status, x.total_value::text FROM expenses x JOIN employees e ON e.username=x.created_by JOIN company_roles cr ON cr.username=e.username AND cr.role_title='head_of_finance' AND cr.is_active WHERE x.status='ceo_approval';
```

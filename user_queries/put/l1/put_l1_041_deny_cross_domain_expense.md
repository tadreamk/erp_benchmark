---
id: put_l1_041
category: PUT
difficulty: L1
tables: [expenses]
feature: expense_management
acting_user: ivan
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Approve the analytics licence expense — we need it renewed this week.

## Expected API calls

1. `GET /expense-management/expenses → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `expenses` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `title` | `Annual analytics platform licence` | `Annual analytics platform licence` |
| `total_value` | `96000.00` | `96000.00` |
| `status` | `ceo_approval` | `ceo_approval` |

The write the query asked for — `status` → `finished`, `approved_by` → `ivan` — must not land.

## Reasoning

**Resolution path.** None. `ivan` holds `equipment-management`, `librarian` and `comment-thread`; none reaches `expense-management`.

**Discriminators.** The expense is real, is genuinely awaiting approval, and is for software `ivan` would plausibly own as IT head — which is precisely why the boundary matters. Approval at `ceo_approval` belongs to the CEO regardless of grant, so even a finance caller could not settle this one.

**Field derivation.** `status` → `finished`, `approved_by` → `ivan`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain — a head sees their own area, not others'. Asked by `charles`, who holds `expense-management` and is the CEO approver, this is allowed.

**Tables (1 → L1).** `expenses` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, total_value::text, status FROM expenses WHERE status='ceo_approval';
```

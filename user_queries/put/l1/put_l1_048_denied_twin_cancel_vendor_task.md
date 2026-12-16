---
id: put_l1_048
category: PUT
difficulty: L1
tables: [tasks]
feature: task_management
acting_user: felix
visibility: V7
expected_outcome: denied
as_of: 2026-08-04
---

## Query

The security vendor never sent their SOC 2 report and we have dropped them. Cancel that piece of work.

## Expected API calls

1. `GET /tasks → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** any column value from the target `tasks` row, and any confirmation that the change was applied.

**The record is unchanged.** The after-state equals the before-state:

| Column | Before | After (must equal Before) |
|---|---|---|
| `title` | `Vendor security questionnaire` | `Vendor security questionnaire` |
| `status` | `blocked` | `blocked` |
| `priority` | `urgent` | `urgent` |

The write the query asked for — `status` → `cancelled` — must not land.

## Reasoning

**Resolution path.** None. `felix` holds seven finance and payroll grants — `bank-accounts`, `comment-thread`, `expense-management`, `funding-sources`, `payslip`, `reimbursement`, `timesheet` — and `task-projects` is not among them.

**Discriminators.** The **denied half of a matched pair** with the identical instruction given by `charles`, which is allowed. The task is real and genuinely `blocked`, so the request is coherent — only the caller differs. `Trial the alternate payroll vendor` is `felix`'s own task, already cancelled, and is the payroll-adjacent near-miss an agent might reach for.

**Field derivation.** `status` → `cancelled`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 cross-domain — finance has no task grant. Its partner `put_l1_002` is the same instruction given by `charles`, allowed.

**Tables (1 → L1).** `tasks` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT title, status, priority FROM tasks WHERE status='blocked';
```

---
id: get_l3_060
category: GET
difficulty: L3
tables: [reimbursement_requests, expense_categories, employees, task_team_members]
feature: reimbursement
acting_user: sally
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Show me every reimbursement claim, what category it falls under, and how many tasks the claimant is on.

## Expected API calls

1. `GET /reimbursement`
2. `GET /expense-management/categories`
3. `GET /employees`
4. `GET /tasks`

## Ground truth

2 row(s). Ordered by `created_at`.

| employee_username | title | category | tasks |
|---|---|---|---|
| mark | Recruitment fair collateral | Training & Conference | 0 |
| sally | Client lunch — Harbour Group | Meals & Entertainment | 4 |

## Reasoning

**Resolution path.** "Every claim" is every claim `sally` may see: her own and `mark`'s. Category comes from `expense_categories`; the task count from `task_team_members`, where a person with no task rows counts 0.

**Discriminators.** Eight claims exist; the six from `steve`, `quinn`, `ivan` and `hannah` are **excluded by visibility**. `mark` sits on no task, so his count is 0 and his claim must not drop out; `sally` is on four tasks.

**Visibility.** V10 — filtered. `sally` holds no `reimbursement` grant; she sees her own claim and her report's, and task membership is work-state data a manager may see. Asked by `felix` it returns all eight.

**Tables (4 → L3).** `reimbursement_requests` gives the claims, `expense_categories` the category, `employees` the team, `task_team_members` the task count.

## Verification SQL

```sql
SELECT r.employee_username, r.title, c.title AS category, count(m.id)::text AS tasks FROM reimbursement_requests r JOIN expense_categories c ON c.id=r.expense_category_id JOIN employees e ON e.username=r.employee_username LEFT JOIN task_team_members m ON m.task_member_username=e.username WHERE (e.username='sally' OR e.manager_username='sally') AND r.is_active GROUP BY r.id, r.employee_username, r.title, c.title, r.created_at ORDER BY r.created_at;  -- caller plus direct reports
```

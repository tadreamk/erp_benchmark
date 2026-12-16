---
id: get_l3_027
category: GET
difficulty: L3
tables: [funding_sources, expenses, reimbursement_requests, employees]
feature: funding_manager
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each funding source that has money allocated against it, how much has been allocated and who claimed it back?

## Expected API calls

1. `GET /funding-sources`
2. `GET /expense-management/expenses`
3. `GET /reimbursement`
4. `GET /employees`

## Ground truth

3 row(s). Ordered by allocated amount desc.

| source_name | allocated | claimants |
|---|---|---|
| Innovation and Technology Fund | 202500.00 | — |
| Corporate Partnership — Harbour Group | 59000.00 | KWOK Hiu Tung Mark |
| Internal R&D Allocation | 8400.00 | — |

## Reasoning

**Resolution path.** Allocation lives inside a JSONB array on the expense; the claimant is reached only where a reimbursement links back to that expense.

**Discriminators.** Most expenses have no linked reimbursement, so the claimant column is mostly empty — that is the true state, not a gap. `mark` is the only claimant, against the Harbour Group partnership. The `Internal R&D Allocation` receives the offsite deposit and has no claimant at all. Summing without expanding the array attributes each expense wholly to its first source and loses the 36,000 split.

**Visibility.** V7 in-domain — `felix` holds `funding-sources`, `expense-management` and `reimbursement`.

**Tables (4 → L3).** `funding_sources` anchors, `expenses` supplies the allocations, `reimbursement_requests` the claim link, `employees` the claimant name.

## Verification SQL

```sql
SELECT f.source_name, sum((alloc->>'amount')::numeric)::text AS allocated, coalesce(string_agg(DISTINCT e.preferred_name, ', '),'—') AS claimants FROM funding_sources f JOIN expenses x ON true CROSS JOIN LATERAL jsonb_array_elements(x.funding_allocation) alloc LEFT JOIN reimbursement_requests r ON r.linked_expense_id=x.id LEFT JOIN employees e ON e.username=r.employee_username WHERE f.id=(alloc->>'funding_source_id')::uuid AND x.is_active GROUP BY f.source_name, f.total_approved ORDER BY sum((alloc->>'amount')::numeric) DESC;
```

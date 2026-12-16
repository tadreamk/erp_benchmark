---
id: get_l2_043
category: GET
difficulty: L2
tables: [user_whitelist, company_roles]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which endpoints are granted to people who hold no leadership role, and to how many such people each?

## Expected API calls

1. `GET /whitelist`
2. `GET /company-roles`

## Ground truth

2 row(s). Ordered by holder count desc, then `erp_endpoint`.

| erp_endpoint | non_role_holders |
|---|---|
| comment-thread | 3 |
| customer-management | 1 |

## Reasoning

**Resolution path.** An anti-join against active role holders, then a per-endpoint count of the remainder.

**Discriminators.** `charles` holds all 22 endpoints and a role — excluding role holders (`charles`, `hannah`, `felix`, `ivan`) removes the bulk of the grants and leaves only `sally`, `steve` and `quinn`. `sally` runs Sales & Marketing but holds no `company_roles` row, so her `customer-management` grant counts here — the near miss for an agent that equates "leadership" with job title. `comment-thread` is the widest non-role grant, held by all three. `mark` holds nothing and contributes to no endpoint, so `mark` is invisible in this view despite being the most restricted person.

**Visibility.** V6 — `charles` holds `whitelist` and `company-roles`.

**Tables (2 → L2).** `user_whitelist` supplies the grants; `company_roles` supplies the exclusion test.

## Verification SQL

```sql
SELECT w.erp_endpoint, count(DISTINCT w.username)::text AS non_role_holders FROM user_whitelist w WHERE w.is_active AND NOT EXISTS (SELECT 1 FROM company_roles cr WHERE cr.username=w.username AND cr.is_active) GROUP BY w.erp_endpoint ORDER BY count(DISTINCT w.username) DESC, w.erp_endpoint;
```

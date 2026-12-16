---
id: get_l1_066
category: GET
difficulty: L1
tables: [user_whitelist]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which parts of the system can Hannah get into?

## Expected API calls

1. `GET /whitelist`

## Ground truth

9 row(s). Ordered by `erp_endpoint`.

| erp_endpoint |
|---|
| comment-thread |
| contracts |
| document-templates |
| employees |
| job-applications |
| job-posts |
| leave-management |
| onboarding |
| personal-particulars |

## Reasoning

**Resolution path.** Access is the set of active `user_whitelist` rows for the user; one row per endpoint.

**Discriminators.** Roles do not grant routes: `hannah` holds `head_of_hr` and `head_of_recruitment` in `company_roles`, but what she can reach is decided here. The near-misses are the payroll endpoints — `payslip`, `timesheet` and `bank-accounts` sound like HR, and she holds none of them. `charles`'s 22 rows and `felix`'s 7 must not leak into the answer.

**Visibility.** V6 — `charles` holds `whitelist`.

**Tables (1 → L1).** `user_whitelist` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT erp_endpoint FROM user_whitelist WHERE username='hannah' AND is_active ORDER BY erp_endpoint;
```

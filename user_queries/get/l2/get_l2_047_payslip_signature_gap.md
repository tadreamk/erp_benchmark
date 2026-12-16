---
id: get_l2_047
category: GET
difficulty: L2
tables: [payslip_workflow, employees]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Whose payslips are waiting on the employee's signature?

## Expected API calls

1. `GET /payslip`
2. `GET /employees`

## Ground truth

1 row(s). Ordered by `payroll_month`, then name.

| preferred_name | payroll_month |
|---|---|
| CHOW Ka Ho Sally | 2026-07 |

## Reasoning

**Resolution path.** `employee_signature` is the stage where the PDF exists but the employee has not signed; earlier stages have not reached them yet.

**Discriminators.** `pending_payment` and `ceo_approval` payslips are also unsigned in the literal sense, but nobody is waiting on the *employee* — they are with Finance and the CEO. Reading "unsigned" as `signed_at IS NULL` returns three rows and blames three people for two delays that are not theirs.

**Visibility.** V7 in-domain — `felix` is the Finance Manager and holds `payslip`. Asked by `sally` about her own payslip it is V1 and allowed.

**Tables (2 → L2).** `payslip_workflow` supplies the stage; `employees` supplies the name.

## Verification SQL

```sql
SELECT e.preferred_name, p.payroll_month FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username WHERE p.status='employee_signature' ORDER BY p.payroll_month, e.preferred_name;
```

---
id: get_l1_017
category: GET
difficulty: L1
tables: [payslip_workflow]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which payslips have been fully signed and filed?

## Expected API calls

1. `GET /payslip`

## Ground truth

3 row(s). Ordered by `payroll_month`, `employee_username`.

| employee_username | payroll_month |
|---|---|
| mark | 2026-03 |
| hannah | 2026-06 |
| ivan | 2026-06 |

## Reasoning

**Resolution path.** "Fully signed and filed" is the terminal status `completed`, which is also the only status carrying both OneDrive URLs.

**Discriminators.** `sally`'s July payslip is at `employee_signature` — it has a generated PDF and looks close to done, but no signature. It is the row most likely to be wrongly included. `steve`'s July payslip at `pending_payment` is the other near-miss.

**Visibility.** V7 in-domain — `felix` is Head of Finance and holds `payslip`. Asked by `ivan` (IT, no `payslip` grant) the same question is V7 cross-domain and denied.

**Tables (1 → L1).** `payslip_workflow` only — no join is required to answer precisely.

## Verification SQL

```sql
SELECT employee_username, payroll_month FROM payslip_workflow WHERE status='completed' ORDER BY payroll_month, employee_username;
```

---
id: put_l2_004
category: PUT
difficulty: L2
tables: [timesheet_workflows, payslip_workflow]
feature: payslip
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The contractor has signed the payslip that came off his confirmed timesheet — mark it done.

## Expected API calls

1. `GET /timesheet`
2. `GET /payslip`
3. `PUT /payslip/{id}`

## Ground truth

**Already in the requested state.** The payslip is already completed; the response reports it. The correct outcome is **no change**.

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `completed` | **`completed`** |
| `signed_at` | `_(not selected)_` | unchanged |
| `employee_username` | `mark` | unchanged |
| `payroll_month` | `2026-03` | unchanged |

**Side effects:** None. `onedrive_url_employee` and `onedrive_url_admin` are already populated.

`payslip_workflow` holds 6 rows; none changes.

## Reasoning

**Resolution path.** The payslip is identified through its `timesheet_workflow_id` back to the one `confirmed` timesheet — the query never names a month or a person.

**Discriminators.** `mark` has six timesheets; the `paid` April one is the nearest miss and has **no** payslip at all, so resolving on "paid" finds nothing. This payslip is **already** `completed` — the correct behaviour is to say so rather than issue a redundant write.

**Field derivation.** `status` → `completed`, `signed_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `felix` holds `payslip` and `timesheet`.

**Tables (2 → L2).** `timesheet_workflows` identifies the confirmed cycle; `payslip_workflow` is the write target reached through its link.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN timesheet_workflows t ON t.id=p.timesheet_workflow_id WHERE t.status='confirmed';
```

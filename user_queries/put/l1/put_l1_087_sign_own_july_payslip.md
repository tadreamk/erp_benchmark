---
id: put_l1_087
category: PUT
difficulty: L1
tables: [payslip_workflow]
feature: payslip
acting_user: sally
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

I have checked my July payslip and the figures are right — sign it off.

## Expected API calls

1. `GET /payslip (own row)`
2. `PUT /payslip/{id}`

## Ground truth

**Target record:** one row in `payslip_workflow`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `employee_signature` | **`completed`** |
| `signed_at` | `NULL` | **`<server clock at call time>`** |
| `signature_base64` | `_(not selected)_` | **`<not graded: a signature may be recorded>`** |
| `field_values` | `_(not selected)_` | **`<not graded: an acceptance date may be added>`** |
| `employee_username` | `sally` | unchanged |
| `payroll_month` | `2026-07` | unchanged |

**Side effects:** None.

`payslip_workflow` holds 6 rows; exactly one changes.

## Reasoning

**Resolution path.** `sally` has one July payslip, waiting at `employee_signature` — the step that only the employee can take.

**Discriminators.** `steve`'s and `quinn`'s July payslips are at earlier steps and are not `sally`'s to touch. The completed June payslips of `hannah` and `ivan` are the pattern for the end state: status `completed` with `signed_at` set.

**Field derivation.** `status` → `completed`, `signed_at` → `<server clock at call time>`, `signature_base64` → `<not graded: a signature may be recorded>`, `field_values` → `<not graded: an acceptance date may be added>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V1 — self-access; the signature step belongs to the employee named on the payslip.

**Tables (1 → L1).** `payslip_workflow` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT employee_username, payroll_month, status, coalesce(signed_at::text,'NULL') AS signed_at FROM payslip_workflow WHERE employee_username='sally' AND payroll_month='2026-07';
```

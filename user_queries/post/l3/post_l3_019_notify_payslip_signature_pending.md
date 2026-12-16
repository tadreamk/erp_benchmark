---
id: post_l3_019
category: POST
difficulty: L3
tables: [payslip_workflow, employees, notifications, notification_recipients]
feature: notification
acting_user: charles
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Remind whoever has a payslip waiting on their signature to sign it.

## Expected API calls

1. `GET /payslip`
2. `GET /employees`
3. `GET /notification-settings/notifications`
4. `POST /notification-settings/notifications`

## Ground truth

**Created in:** `notifications`

| Column | Value | Source |
|---|---|---|
| `notification_type` | a payslip-signature event code of the agent's choosing | agent |
| `entity_type` | `payslip_workflow` | agent |
| `entity_id` | sally's July payslip id | agent |
| `title` | free text reminder | agent |
| `message` | optional; may be null | agent |
| `extra_data` | `{}` | default |
| `created_by` | `charles` | server |
| `username` | sally — recipient row | agent |

**Created in:** `notification_recipients` — `username` above belong to this child row, written with the `notifications` row.

**Row count:** `notifications` goes from 30 to 31.

**Side effects:** One recipient row for `sally`; the unread count rises by one.

**Graded strictly:** exactly one new row, `notification_type`, `entity_type`, `entity_id`, `title`, `message`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** One payslip is at `employee_signature` — `sally`'s July payslip; the notification points at it and fans out to its owner.

**Discriminators.** The notification alone reaches nobody — a `notification_recipients` row is a **second insert** and the create succeeds without it. `quinn`'s payslip at `ceo_approval` is waiting on the CEO, not on `quinn`, and `steve`'s at `pending_payment` is waiting on Finance.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — the reminder sits on the payroll workflow, and `charles` holds both `payslip` and `notification-settings`. `felix` runs payroll but holds no `notification-settings` grant, so the same request from `felix` would stop at the notification create.

**Tables (4 → L3).** `payslip_workflow` supplies the stage and `entity_id`, `employees` the recipient, `notifications` and `notification_recipients` are the two write targets.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.id::text, p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username WHERE p.status='employee_signature';

-- after: exactly one new row
SELECT count(*) FROM public.notifications;   -- expect 31
```

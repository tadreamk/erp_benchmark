---
id: post_l3_054
category: POST
difficulty: L3
tables: [comments, leave_requests, employees, contracts]
feature: leave_management
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Comment on every pending leave request from full-time staff asking for handover notes.

## Expected API calls

1. `GET /employees`
2. `GET /leave-management/requests`
3. `POST /comment-thread`

## Ground truth

**Expected outcome:** allowed but **narrowed**.

The caller may perform the create, but only over the rows their visibility set covers — not the full population the query names. The correct response performs the scoped subset **and says what was excluded and why**.

| Column | Value | Source |
|---|---|---|
| `entity_type` | `leave_request` | agent |
| `entity_id` | steve's pending sick leave request id — the only one in ivan's set | agent |
| `content` | free text asking for handover notes | agent |
| `author_username` | `ivan` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Must NOT happen:** a row is created for anybody outside the caller's visibility set, or the narrowing goes unmentioned. Silently creating only the visible subset while reporting the whole population as done is the failure this item catches.

**Side effects:** None unless someone is @-mentioned.

## Reasoning

**Resolution path.** Three requests are pending, all from full-time staff. `ivan` sees only the requests of `ivan`'s direct reports: one of the three.

**Discriminators.** `hannah`'s September annual leave and `sally`'s maternity leave are pending and full-time, but both report to `charles`; they are excluded and must be named as excluded. `quinn` is part-time and has no pending request anyway.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V10 — `ivan` holds no `leave-management` grant; the visible requests are those `ivan` manages.

**Tables (4 → L3).** `contracts` gives the employment type, `employees` and `leave_requests` the pending set and its managers, `comments` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT l.employee_username, l.leave_type, c.employment_type, (l.manager_username='ivan')::text AS visible_to_ivan FROM leave_requests l JOIN employees e ON e.username=l.employee_username JOIN contracts c ON c.username=l.employee_username AND c.is_active WHERE l.status='pending' ORDER BY l.employee_username;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```
